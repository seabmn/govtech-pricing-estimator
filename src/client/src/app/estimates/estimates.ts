import { Component, OnInit, signal, computed, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PricingStateService } from '../pricing-state.service';
import { HttpClient } from '@angular/common/http';

@Component({
  selector: 'app-estimates',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './estimates.html',
  styleUrl: './estimates.scss'
})
export class EstimatesComponent implements OnInit {
  readonly state = inject(PricingStateService);
  private readonly http = inject(HttpClient);
  readonly searchQuery = signal<string>('');
  readonly auditEntries = signal<{ action: string, timestampUtc: string, actorPersona: string, summary: string }[]>([]);
  readonly selectedAuditEstimateTitle = signal<string>('');
  selectedEstimateId: string | null = null;

  ngOnInit() {
    this.state.loadEstimates();
  }

  async loadAudit(estOrId: { id: string, title?: string } | string) {
    const id = typeof estOrId === 'string' ? estOrId : estOrId.id;
    const title = typeof estOrId === 'string' ? 'Estimate' : (estOrId.title || 'Untitled Estimate');
    this.selectedEstimateId = id;
    this.selectedAuditEstimateTitle.set(title);
    try {
      const entries = await this.http.get<{ action: string, timestampUtc: string, actorPersona: string, summary: string }[]>(`/api/estimates/${id}/audit`).toPromise() || [];
      this.auditEntries.set(entries);
    } catch (e: unknown) {
      console.error(e);
      this.auditEntries.set([]);
      this.state.showError(this.state.t('errorLoadingAudit'));
    }
  }

  readonly filteredEstimates = computed(() => {
    const q = this.searchQuery().toLowerCase().trim();
    const list = this.state.savedEstimates();
    if (!q) return list;
    return list.filter(est => 
      (est.title || '').toLowerCase().includes(q) ||
      (est.id || '').toLowerCase().includes(q)
    );
  });
}
