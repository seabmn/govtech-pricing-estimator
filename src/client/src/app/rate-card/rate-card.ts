import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-rate-card',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './rate-card.html',
  styleUrl: './rate-card.scss'
})
export class RateCardComponent implements OnInit {
  readonly state = inject(PricingStateService);

  ngOnInit() {
    this.state.loadRoles();
    this.state.loadRateCardVersions();
  }

  publishNewVersion() {
    const nextNum = this.state.rateCardVersions().length + 1;
    const label = `v1.${nextNum}`;
    this.state.publishRateCardVersion(label, 5.00);
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  updateRoleRate(roleName: string, value: any) {
    const version = this.state.activeRateCardVersion();
    if (!version) return;
    const num = Number(value) || 0;
    const currentRates = { ...(version.rates || {}) };
    currentRates[roleName] = num;
    this.state.updateRateCardRates(version.id, currentRates);
  }

  lockAndPublish() {
    const version = this.state.activeRateCardVersion();
    if (!version) return;
    this.state.lockAndPublishVersion(version.id);
  }
}
