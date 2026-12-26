import { Component, inject, computed } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NotificationService } from './notification.service';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-notification-banner',
  standalone: true,
  imports: [CommonModule],
  template: `
    @if (notification()) {
      <div class="govuk-notification-banner" 
           [class.govuk-notification-banner--success]="notification()?.type === 'success'"
           [class.govuk-notification-banner--error]="notification()?.type === 'error'"
           role="alert" 
           aria-labelledby="govuk-notification-banner-title"
           data-module="govuk-notification-banner">
        <div class="govuk-notification-banner__header">
          <h2 class="govuk-notification-banner__title" id="govuk-notification-banner-title">
            {{ notification()?.type || '' }}
          </h2>
        </div>
        <div class="govuk-notification-banner__content">
          <p class="govuk-notification-banner__heading">{{ notification()?.message || '' }}</p>
        </div>
      </div>
    }
  `,
  styles: [`
    :host { display: block; margin-bottom: 20px; }
  `]
})
export class NotificationComponent {
  private notificationService = inject(NotificationService);
  private state = inject(PricingStateService);

  notification = computed(() => {
    return this.notificationService.notification();
  });
}
