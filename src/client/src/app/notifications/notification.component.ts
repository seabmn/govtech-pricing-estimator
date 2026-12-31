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
           [class.govuk-notification-banner--warning]="notification()?.type === 'warning'"
           role="alert" 
           aria-labelledby="govuk-notification-banner-title"
           data-testid="notification-banner"
           data-module="govuk-notification-banner">
        <div class="govuk-notification-banner__header">
          <h2 class="govuk-notification-banner__title" id="govuk-notification-banner-title">
            {{ notification()?.type === 'success' ? state.t('success') : (notification()?.type === 'warning' ? state.t('warning') : state.t('error')) }}
          </h2>
        </div>
        <div class="govuk-notification-banner__content">
          <p class="govuk-notification-banner__heading">
            {{ state.t(notification()?.messageKey || '') }}{{ notification()?.detail ? notification()?.detail : '' }}
          </p>
          <button type="button" 
                  class="govuk-button govuk-button--secondary govuk-!-margin-top-2 govuk-!-margin-bottom-0" 
                  [attr.aria-label]="state.t('dismiss')"
                  (click)="dismiss()">
            {{ state.t('dismiss') }}
          </button>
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
  readonly state = inject(PricingStateService);

  notification = computed(() => {
    return this.notificationService.notification();
  });

  dismiss() {
    this.notificationService.clear();
  }
}
