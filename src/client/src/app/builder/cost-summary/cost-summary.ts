import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PricingStateService } from '../../pricing-state.service';

@Component({
  selector: 'app-cost-summary',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './cost-summary.html',
  styleUrl: './cost-summary.scss'
})
export class CostSummaryComponent {
  readonly state = inject(PricingStateService);
}
