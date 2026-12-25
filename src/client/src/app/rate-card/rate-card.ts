import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-rate-card',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './rate-card.html',
  styleUrl: './rate-card.scss'
})
export class RateCardComponent implements OnInit {
  readonly state = inject(PricingStateService);

  ngOnInit() {
    this.state.loadRoles();
  }
}
