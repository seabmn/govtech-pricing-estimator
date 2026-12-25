import { Component, OnInit, signal, computed, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-estimates',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './estimates.html',
  styleUrl: './estimates.scss'
})
export class EstimatesComponent implements OnInit {
  readonly state = inject(PricingStateService);
  readonly searchQuery = signal<string>('');

  ngOnInit() {
    this.state.loadEstimates();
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
