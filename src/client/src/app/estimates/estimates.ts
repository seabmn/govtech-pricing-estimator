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
  auditEntries: { action: string, timestampUtc: string, summary: string }[] = [];
  selectedEstimateId: string | null = null;

  ngOnInit() {
    this.state.loadEstimates();
  }

  async loadAudit(id: string) {
    this.selectedEstimateId = id;
    this.auditEntries = await this.http.get<{ action: string, timestampUtc: string, summary: string }[]>(`/api/estimates/${id}/audit`).toPromise() || [];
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
