import { Component, OnInit, signal, computed, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { DragDropModule, CdkDragDrop } from '@angular/cdk/drag-drop';
import { SupportedLocale, TRANSLATIONS } from './i18n';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule, DragDropModule],
  templateUrl: './app.html',
  styleUrl: './app.scss'
})
export class App implements OnInit {
  private http = inject(HttpClient);

  readonly currentLocale = signal<SupportedLocale>(
    (localStorage.getItem('govtech_locale') as SupportedLocale) || 'en-GB'
  );

  setLocale(locale: SupportedLocale) {
    this.currentLocale.set(locale);
    localStorage.setItem('govtech_locale', locale);
    if (typeof document !== 'undefined') {
      document.documentElement.lang = locale;
    }
  }

  t(key: string): string {
    const dict = TRANSLATIONS[this.currentLocale()] || TRANSLATIONS['en-GB'];
    return dict[key] || TRANSLATIONS['en-GB'][key] || key;
  }

  readonly rolePalette = signal<Array<{ name: string; rate: number }>>([
    { name: 'Junior Dev', rate: 450 },
    { name: 'Senior Dev', rate: 650 },
    { name: 'Principal Architect', rate: 850 },
    { name: 'Delivery Lead', rate: 750 }
  ]);

  readonly workstreams = signal<string[]>(['Discovery', 'Alpha', 'Beta', 'Live']);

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
    this.allocations.update(list =>
      list.map(a => a.id === id ? { ...a, workstream: newWorkstream } : a)
    );
  }

  readonly estimateTitle = signal<string>('GovTech Project Estimate');
  readonly discountPercent = signal<number>(0);
  readonly contingencyPercent = signal<number>(15);
  readonly vatPercent = signal<number>(20);

  readonly allocations = signal<Array<{
    id: string;
    workstream: string;
    role: string;
    days: number;
    dayRate: number;
  }>>([]);

  readonly savedEstimates = signal<any[]>([]);
  readonly currentEstimateId = signal<string | null>(null);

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

  ngOnInit() {
    if (typeof document !== 'undefined') {
      document.documentElement.lang = this.currentLocale();
    }
    this.loadRoles();
    this.loadWorkstreams();
    this.loadEstimates();
  }

  loadRoles() {
    this.http.get<Record<string, number>>('/api/roles').subscribe({
      next: (rates) => {
        if (rates && Object.keys(rates).length > 0) {
          this.roles.set(rates);
          const palette = Object.entries(rates).map(([name, rate]) => ({ name, rate }));
          this.rolePalette.set(palette);
        }
      },
      error: () => {}
    });
  }

  loadWorkstreams() {
    this.http.get<string[]>('/api/workstreams').subscribe({
      next: (wsList) => {
        if (wsList && wsList.length > 0) {
          this.workstreams.set(wsList);
        }
      },
      error: () => {}
    });
  }

  loadEstimates() {
    this.http.get<any[]>('/api/estimates').subscribe({
      next: (estimates) => {
        this.savedEstimates.set(estimates || []);
      },
      error: () => {
        this.savedEstimates.set([]);
      }
    });
  }

  drop(event: CdkDragDrop<any>, targetWorkstream: string) {
    const item = event.item.data;
    if (item && item.name) {
      // Dragged from palette
      const rate = this.roles()[item.name] ?? item.rate ?? 500;
      const newAlloc = {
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

  addRole(role: { name: string; rate: number }, workstream: string = 'Discovery') {
    const rate = this.roles()[role.name] ?? role.rate ?? 500;
    const newAlloc = {
      id: Math.random().toString(36).substring(2, 9),
      workstream: workstream,
      role: role.name,
      days: 5,
      dayRate: rate
    };
    this.allocations.update(list => [...list, newAlloc]);
  }

  removeAllocation(id: string) {
    this.allocations.update(list => list.filter(a => a.id !== id));
  }

  updateDays(id: string, days: any) {
    const num = Number(days);
    this.allocations.update(list =>
      list.map(a => a.id === id ? { ...a, days: isNaN(num) ? 0 : num } : a)
    );
  }

  getAllocationsForWorkstream(workstream: string) {
    return this.allocations().filter(a => a.workstream === workstream);
  }

  newEstimate() {
    this.currentEstimateId.set(null);
    this.estimateTitle.set('GovTech Project Estimate');
    this.discountPercent.set(0);
    this.contingencyPercent.set(15);
    this.vatPercent.set(20);
    this.allocations.set([]);
  }

  saveEstimate() {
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
      this.http.put<any>(`/api/estimates/${id}`, payload).subscribe({
        next: () => {
          this.loadEstimates();
          alert(this.t('estimateUpdated'));
        },
        error: (err) => {
          alert(this.t('errorUpdating') + (err.error?.message || err.message));
        }
      });
    } else {
      this.http.post<any>('/api/estimates', payload).subscribe({
        next: (created) => {
          this.currentEstimateId.set(created.id);
          this.loadEstimates();
          alert(this.t('estimateSaved'));
        },
        error: (err) => {
          alert(this.t('errorSaving') + (err.error?.message || err.message));
        }
      });
    }
  }

  loadEstimate(est: any) {
    this.currentEstimateId.set(est.id);
    this.estimateTitle.set(est.title || 'Untitled Estimate');
    this.discountPercent.set(est.discountPercent ?? 0);
    this.contingencyPercent.set(est.contingencyPercent ?? 15);
    this.vatPercent.set(est.vatPercent ?? 20);
    const loadedAllocs = (est.allocations || []).map((a: any) => ({
      id: Math.random().toString(36).substring(2, 9),
      workstream: a.workstream,
      role: a.role,
      days: a.days,
      dayRate: a.dayRate
    }));
    this.allocations.set(loadedAllocs);
  }

  deleteEstimate(id: string, event: Event) {
    event.stopPropagation();
    if (confirm(this.t('deleteEstimateConfirm'))) {
      this.http.delete(`/api/estimates/${id}`).subscribe({
        next: () => {
          this.loadEstimates();
          if (this.currentEstimateId() === id) {
            this.newEstimate();
          }
        },
        error: () => {
          alert(this.t('errorDeleting'));
        }
      });
    }
  }

  formatCurrency(amount: number): string {
    return '£' + (Number(amount) || 0).toLocaleString('en-GB', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }
}
