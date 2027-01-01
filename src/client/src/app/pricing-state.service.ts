import { Injectable, signal, computed, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { CdkDragDrop } from '@angular/cdk/drag-drop';
import { SupportedLocale, TRANSLATIONS } from './i18n';
import { NotificationService } from './notifications/notification.service';

export interface Persona {
  code: string;
  name: string;
  canSave: boolean;
  canDelete: boolean;
  canEditRateCard: boolean;
  canRePrice: boolean;
  maxDiscount: number;
}

export interface AllocationItem {
  id: string;
  workstream: string;
  role: string;
  days: number;
  dayRate: number;
}

export interface WorkstreamAllocationDto {
  workstream: string;
  role: string;
  days: number;
  dayRate: number;
  totalCost: number;
  totalInternalCost: number;
}

export interface EstimateDto {
  id: string;
  title: string;
  rateCardVersionId?: string;
  rateCardVersionLabel?: string;
  subtotal: number;
  discountPercent: number;
  discountAmount: number;
  discountedSubtotal: number;
  contingencyPercent: number;
  contingencyAmount: number;
  netTotal: number;
  vatPercent: number;
  vatAmount: number;
  grossTotal: number;
  totalInternalCost: number;
  grossMarginAmount: number;
  grossMarginPercent: number;
  createdAt: string;
  updatedAt?: string | null;
  allocations: WorkstreamAllocationDto[];
}

export interface RateCardVersionDto {
  id: string;
  versionLabel: string;
  effectiveFromUtc: string;
  defaultAnnualUpliftPercent: number;
  isLocked: boolean;
  createdByPersona: string;
  rates: Record<string, number>;
  roleRateDetails: { name: string; dayRate: number; sfiaLevel: string; description: string }[];
}

@Injectable({
  providedIn: 'root'
})
export class PricingStateService {
  private http = inject(HttpClient);
  private router = inject(Router);
  private notificationService = inject(NotificationService);

  readonly currentLocale = signal<SupportedLocale>(
    (typeof localStorage !== 'undefined' && localStorage.getItem('govtech_locale') as SupportedLocale) || 'en-GB'
  );

  readonly activePersona = signal<string>(
    (typeof localStorage !== 'undefined' && localStorage.getItem('govtech_active_persona')) || 'CommercialDirector'
  );

  readonly personas = signal<Persona[]>([
    { code: 'BidViewer', name: 'Bid Reviewer', canSave: false, canDelete: false, canEditRateCard: false, canRePrice: false, maxDiscount: 0 },
    { code: 'DeliveryManager', name: 'Delivery Manager', canSave: true, canDelete: false, canEditRateCard: false, canRePrice: true, maxDiscount: 10 },
    { code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, canRePrice: true, maxDiscount: 100 }
  ]);

  readonly restrictionMessage = signal<string | null>(null);

  setActivePersona(code: string) {
    this.activePersona.set(code);
    if (typeof localStorage !== 'undefined') {
      localStorage.setItem('govtech_active_persona', code);
    }
    this.restrictionMessage.set(null);
  }

  readonly currentPersonaObj = computed(() => {
    const code = this.activePersona();
    return this.personas().find(p => p.code === code) || this.personas().find(p => p.code === 'CommercialDirector') || { code: 'CommercialDirector', canSave: true, canDelete: true, canEditRateCard: true, canRePrice: true, maxDiscount: 100 };
  });

  setDiscountPercent(val: number | string) {
    this.notificationService.clearSuccess();
    const num = Number(val) || 0;
    const max = this.currentPersonaObj().maxDiscount ?? 100;
    if (num > max) {
      this.restrictionMessage.set(this.currentPersonaObj().code === 'BidViewer' ? this.t('bidViewerRestriction') : this.t('deliveryManagerRestriction'));
      this.discountPercent.set(max);
    } else {
      this.restrictionMessage.set(null);
      this.discountPercent.set(num);
    }
  }

  loadPersonas() {
    this.http.get<Persona[]>('/api/personas').subscribe({
      next: (list) => {
        if (list && list.length > 0) {
          this.personas.set(list);
        }
      },
      error: () => {
        // ignored
      }
    });
  }

  readonly rateCardVersions = signal<RateCardVersionDto[]>([]);
  readonly activeRateCardVersion = signal<RateCardVersionDto | null>(null);

  loadRateCardVersions() {
    this.http.get<RateCardVersionDto[]>('/api/rate-card-versions').subscribe({
      next: (versions) => {
        this.rateCardVersions.set(versions || []);
        if (versions && versions.length > 0) {
          this.activeRateCardVersion.set(versions[0]);
        }
      },
      error: () => {
        // ignored
      }
    });
  }

  publishRateCardVersion(versionLabel: string, upliftPercent: number) {
    if (!this.currentPersonaObj().canEditRateCard) {
      const msg = this.t('rateCardEditRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    const payload = { versionLabel, defaultAnnualUpliftPercent: upliftPercent };
    this.http.post<RateCardVersionDto>('/api/rate-card-versions', payload).subscribe({
      next: (created) => {
        this.loadRateCardVersions();
        this.activeRateCardVersion.set(created);
        this.notificationService.show('success', 'rateCardVersionPublished');
      },
      error: (err: { error?: { message?: string }; message?: string }) => {
        const errMsg = err.error?.message || err.message || 'Unauthorized';
        this.notificationService.show('error', 'errorPublishingRateCard', errMsg);
      }
    });
  }

  updateRateCardRates(id: string, rates: Record<string, number>) {
    if (!this.currentPersonaObj().canEditRateCard) {
      const msg = this.t('rateCardEditRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    this.http.put<RateCardVersionDto>(`/api/rate-card-versions/${id}/rates`, { rates }).subscribe({
      next: (updated) => {
        this.loadRateCardVersions();
        this.activeRateCardVersion.set(updated);
        this.notificationService.show('success', 'Rates updated successfully');
      },
      error: (err: { error?: { message?: string; detail?: string }; status?: number; message?: string }) => {
        const msg = err.error?.detail || err.error?.message || err.message || 'Error updating rates';
        if (err?.status === 409) {
          this.notificationService.show('error', 'Rate card version is locked and immutable.');
        } else if (err?.status === 403) {
          this.notificationService.show('error', 'Unauthorized');
        } else {
          this.notificationService.show('error', msg);
        }
      }
    });
  }

  lockAndPublishVersion(id: string) {
    if (!this.currentPersonaObj().canEditRateCard) {
      const msg = this.t('rateCardEditRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    this.http.post<RateCardVersionDto>(`/api/rate-card-versions/${id}/publish`, {}).subscribe({
      next: (published) => {
        this.loadRateCardVersions();
        this.activeRateCardVersion.set(published);
        this.notificationService.show('success', 'Rate card version locked and published successfully!');
      },
      error: (err: { error?: { message?: string; detail?: string }; status?: number; message?: string }) => {
        const msg = err.error?.detail || err.error?.message || err.message || 'Error publishing rate card';
        if (err?.status === 400) {
          this.notificationService.show('error', 'Validation error: Cannot publish rate card with missing or invalid role rates.');
        } else if (err?.status === 403) {
          this.notificationService.show('error', 'Unauthorized');
        } else {
          this.notificationService.show('error', msg);
        }
      }
    });
  }

  repriceEstimate(id: string) {
    if (!this.currentPersonaObj().canRePrice) {
      const msg = this.t('repriceRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    this.http.post<EstimateDto>(`/api/estimates/${id}/reprice-latest`, {}).subscribe({
      next: (updated) => {
        this.loadEstimates();
        this.notificationService.show('success', this.t('repriceSuccess'));
        if (this.currentEstimateId() === id) {
          this.loadEstimate(updated);
        }
      },
      error: (err: { status?: number; error?: { message?: string } }) => {
        if (err?.status === 409) {
          this.notificationService.show('warning', 'Estimate is already on the latest rate card version.');
        } else if (err?.status === 403) {
          this.notificationService.show('error', 'Unauthorized');
        } else {
          this.notificationService.show('error', 'Error repricing estimate: ' + (err.error?.message || 'Unknown error'));
        }
      }
    });
  }

  showError(message: string) {
    this.notificationService.show('error', message);
  }

  setLocale(locale: SupportedLocale) {
    this.currentLocale.set(locale);
    if (typeof localStorage !== 'undefined') {
      localStorage.setItem('govtech_locale', locale);
    }
    if (typeof document !== 'undefined') {
      document.documentElement.lang = locale;
    }
  }

  t(key: string): string {
    const dict = TRANSLATIONS[this.currentLocale()] || TRANSLATIONS['en-GB'];
    return dict[key] || TRANSLATIONS['en-GB'][key] || key;
  }

  readonly rolePalette = [
    { name: 'Junior Dev', rate: 450, sfia: 'Level 3', desc: 'Assists in software development and coding under supervision.' },
    { name: 'Senior Dev', rate: 650, sfia: 'Level 4', desc: 'Designs, codes, and tests complex software components independently.' },
    { name: 'Principal Architect', rate: 850, sfia: 'Level 6', desc: 'Provides technical leadership, architecture strategy, and governance.' },
    { name: 'Delivery Lead', rate: 750, sfia: 'Level 5', desc: 'Manages multidisciplinary agile delivery teams and stakeholder engagement.' }
  ];

  readonly workstreams = signal<string[]>(['Discovery', 'Alpha', 'Beta', 'Live']);

  loadWorkstreams() {
    this.http.get<string[]>('/api/workstreams').subscribe({
      next: (wsList) => {
        if (wsList && wsList.length > 0) {
          this.workstreams.set(wsList);
        }
      },
      error: () => {
        // ignored
      }
    });
  }

  readonly roleEntries = computed(() => Object.entries(this.roles()).map(([name, rate]) => ({ name, rate })));
  readonly roles = signal<Record<string, number>>({
    'Junior Dev': 450,
    'Senior Dev': 650,
    'Principal Architect': 850,
    'Delivery Lead': 750
  });

  readonly selectedTargetWorkstreams = signal<Record<string, string>>({
    'Junior Dev': 'Discovery',
    'Senior Dev': 'Discovery',
    'Principal Architect': 'Discovery',
    'Delivery Lead': 'Discovery'
  });

  setTargetWorkstream(roleName: string, ws: string) {
    this.selectedTargetWorkstreams.update(map => ({ ...map, [roleName]: ws }));
  }

  addRoleToSelectedWorkstream(role: { name: string; rate: number }) {
    const ws = this.selectedTargetWorkstreams()[role.name] || 'Discovery';
    this.addRole(role, ws);
  }

  moveAllocation(id: string, newWorkstream: string) {
    this.notificationService.clearSuccess();
    this.allocations.update(list =>
      list.map(a => a.id === id ? { ...a, workstream: newWorkstream } : a)
    );
  }

  readonly estimateTitle = signal<string>('GovTech Project Estimate');
  readonly discountPercent = signal<number>(0);
  readonly contingencyPercent = signal<number>(15);
  readonly vatPercent = signal<number>(20);

  readonly allocations = signal<AllocationItem[]>([]);

  readonly savedEstimates = signal<EstimateDto[]>([]);
  readonly currentEstimateId = signal<string | null>(null);
  readonly isSaving = signal<boolean>(false);
  readonly isDragging = signal<boolean>(false);

  // Computed summary
  readonly subtotal = computed(() => {
    return this.allocations().reduce((sum, item) => sum + (Number(item.days) || 0) * Number(item.dayRate), 0);
  });

  readonly discountAmount = computed(() => {
    return Math.round((this.subtotal() * (Number(this.discountPercent()) || 0) / 100) * 100) / 100;
  });

  readonly discountedSubtotal = computed(() => {
    return this.subtotal() - this.discountAmount();
  });

  readonly contingencyAmount = computed(() => {
    return Math.round((this.discountedSubtotal() * (Number(this.contingencyPercent()) || 0) / 100) * 100) / 100;
  });

  readonly netTotal = computed(() => {
    return this.discountedSubtotal() + this.contingencyAmount();
  });

  readonly vatAmount = computed(() => {
    return Math.round((this.netTotal() * (Number(this.vatPercent()) || 0) / 100) * 100) / 100;
  });

  readonly grossTotal = computed(() => {
    return this.netTotal() + this.vatAmount();
  });

  readonly noReturnPredicate = () => false;

  loadRoles() {
    this.http.get<Record<string, number>>('/api/roles').subscribe({
      next: (rates) => {
        if (rates && Object.keys(rates).length > 0) {
          this.roles.set(rates);
        }
      },
      error: () => {
        // ignored
      }
    });
  }

  loadEstimates() {
    this.http.get<EstimateDto[]>('/api/estimates').subscribe({
      next: (estimates) => {
        this.savedEstimates.set(estimates || []);
      },
      error: () => {
        this.savedEstimates.set([]);
      }
    });
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  drop(event: CdkDragDrop<any>, targetWorkstream: string) {
    this.notificationService.clearSuccess();
    const item = event.item.data as { name?: string; rate?: number; id?: string };
    if (item && item.name) {
      // Dragged from palette
      const rate = this.roles()[item.name] ?? item.rate ?? 500;
      const newAlloc: AllocationItem = {
        id: Math.random().toString(36).substring(2, 9),
        workstream: targetWorkstream,
        role: item.name,
        days: 5,
        dayRate: rate
      };
      this.allocations.update(list => [...list, newAlloc]);
    } else if (item && item.id) {
      // Moved between workstreams
      this.allocations.update(list =>
        list.map(a => a.id === item.id ? { ...a, workstream: targetWorkstream } : a)
      );
    }
  }

  addRole(role: { name: string; rate: number }, workstream = 'Discovery') {
    this.notificationService.clearSuccess();
    const rate = this.roles()[role.name] ?? role.rate ?? 500;
    const newAlloc: AllocationItem = {
      id: Math.random().toString(36).substring(2, 9),
      workstream: workstream,
      role: role.name,
      days: 5,
      dayRate: rate
    };
    this.allocations.update(list => [...list, newAlloc]);
  }

  removeAllocation(id: string) {
    this.notificationService.clearSuccess();
    this.allocations.update(list => list.filter(a => a.id !== id));
  }

  updateDays(id: string, days: number | string) {
    this.notificationService.clearSuccess();
    const num = Number(days);
    this.allocations.update(list =>
      list.map(a => a.id === id ? { ...a, days: isNaN(num) ? 0 : num } : a)
    );
  }

  getWorkstreamSpend(workstream: string): number { return this.getAllocationsForWorkstream(workstream).reduce((s, a) => s + (Number(a.days) || 0) * Number(a.dayRate), 0); }
  getWorkstreamSharePercent(workstream: string): number { const sub = this.subtotal(); return sub > 0 ? Math.round((this.getWorkstreamSpend(workstream) / sub) * 100) : 0; }
  getAllocationsForWorkstream(workstream: string) {
    return this.allocations().filter(a => a.workstream === workstream);
  }

  newEstimate() {
    this.notificationService.clearSuccess();
    this.currentEstimateId.set(null);
    this.estimateTitle.set('GovTech Project Estimate');
    this.discountPercent.set(0);
    this.contingencyPercent.set(15);
    this.vatPercent.set(20);
    this.allocations.set([]);
  }

  saveEstimate() {
    if (this.isSaving()) {
      return;
    }
    if (!this.currentPersonaObj().canSave) {
      const msg = this.t('bidViewerRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    this.isSaving.set(true);
    const payload = {
      title: this.estimateTitle(),
      discountPercent: Number(this.discountPercent()) || 0,
      contingencyPercent: Number(this.contingencyPercent()) || 15,
      vatPercent: Number(this.vatPercent()) || 20,
      allocations: this.allocations().map(a => ({
        workstream: a.workstream,
        role: a.role,
        days: Number(a.days) || 0,
        dayRate: Number(a.dayRate) || 0,
        totalCost: (Number(a.days) || 0) * Number(a.dayRate)
      }))
    };

    const id = this.currentEstimateId();
    if (id) {
      this.http.put<unknown>(`/api/estimates/${id}`, payload).subscribe({
        next: () => {
          this.isSaving.set(false);
          this.loadEstimates();
          this.notificationService.show('success', 'estimateUpdated');
        },
        error: (err: { error?: { message?: string; suggestedTitle?: string }; message?: string; name?: string; status?: number }) => {
          this.isSaving.set(false);
          if (err?.status === 409 && err.error?.suggestedTitle) {
            this.estimateTitle.set(err.error.suggestedTitle);
            this.notificationService.show('warning', this.t('duplicateTitleWarning'), err.error.suggestedTitle);
          } else if (err?.name === 'TimeoutError' || err?.message?.includes('Timeout') || err?.status === 0) {
            this.notificationService.show('error', 'errorTimeout');
          } else {
            this.notificationService.show('error', 'errorUpdating', err.error?.message || err.message);
          }
        }
      });
    } else {
      this.http.post<EstimateDto>('/api/estimates', payload).subscribe({
        next: (created) => {
          this.isSaving.set(false);
          this.currentEstimateId.set(created.id);
          this.loadEstimates();
          this.notificationService.show('success', 'estimateSaved');
        },
        error: (err: { error?: { message?: string; suggestedTitle?: string }; message?: string; name?: string; status?: number }) => {
          this.isSaving.set(false);
          if (err?.status === 409 && err.error?.suggestedTitle) {
            this.estimateTitle.set(err.error.suggestedTitle);
            this.notificationService.show('warning', this.t('duplicateTitleWarning'), err.error.suggestedTitle);
          } else if (err?.name === 'TimeoutError' || err?.message?.includes('Timeout') || err?.status === 0) {
            this.notificationService.show('error', 'errorTimeout');
          } else {
            this.notificationService.show('error', 'errorSaving', err.error?.message || err.message);
          }
        }
      });
    }
  }

  loadEstimate(est: EstimateDto) {
    this.currentEstimateId.set(est.id);
    this.estimateTitle.set(est.title || 'Untitled Estimate');
    this.discountPercent.set(est.discountPercent ?? 0);
    this.contingencyPercent.set(est.contingencyPercent ?? 15);
    this.vatPercent.set(est.vatPercent ?? 20);
    const loadedAllocs: AllocationItem[] = (est.allocations || []).map(a => ({
      id: Math.random().toString(36).substring(2, 9),
      workstream: a.workstream,
      role: a.role,
      days: a.days,
      dayRate: a.dayRate
    }));
    this.allocations.set(loadedAllocs);
    this.router.navigate(['/builder']);
  }

  deleteEstimate(id: string, event: Event) {
    event.stopPropagation();
    if (!this.currentPersonaObj().canDelete) {
      const msg = this.currentPersonaObj().code === 'BidViewer' ? this.t('bidViewerRestriction') : this.t('deliveryManagerRestriction');
      this.restrictionMessage.set(msg);
      this.notificationService.show('error', msg);
      return;
    }
    this.http.delete(`/api/estimates/${id}`).subscribe({
        next: () => {
          this.loadEstimates();
          this.notificationService.show('success', 'estimateDeleted');
          if (this.currentEstimateId() === id) {
            this.newEstimate();
          }
        },
        error: () => {
          this.notificationService.show('error', 'errorDeleting');
        }
      });
  }

  getInternalCostRate(role: string): number {
    const internalRates: Record<string, number> = {
      'Junior Dev': 300,
      'Senior Dev': 420,
      'Principal Architect': 550,
      'Delivery Lead': 480,
      'Junior Developer': 300,
      'Senior Developer': 420,
      'Delivery / Project Manager': 480
    };
    return internalRates[role] || (this.roles()[role] || 500) * 0.65;
  }

  formatCurrency(amount: number): string {
    return '\u00A3' + (Number(amount) || 0).toLocaleString('en-GB', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  readonly totalInternalCost = computed(() => {
    return Math.round(this.allocations().reduce((sum, item) => sum + (Number(item.days) || 0) * this.getInternalCostRate(item.role), 0) * 100) / 100;
  });

  readonly grossMarginAmount = computed(() => {
    return this.netTotal() - this.totalInternalCost();
  });

  readonly grossMarginPercent = computed(() => {
    return this.netTotal() > 0 ? Math.round((this.grossMarginAmount() / this.netTotal()) * 10000) / 100 : 0;
  });
}

