import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NotificationService } from './notification.service';

@Component({
  selector: 'app-notification-banner',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div *ngIf="notification$ | async as notification" 
         [class]="'govuk-notification-banner ' + (notification.type === 'success' ? 'govuk-notification-banner--success' : 'govuk-notification-banner--error')"
         role="alert" 
         aria-labelledby="govuk-notification-banner-title"
         data-module="govuk-notification-banner">
      <div class="govuk-notification-banner__header">
        <h2 class="govuk-notification-banner__title" id="govuk-notification-banner-title">
          {{ notification.type === 'success' ? 'Success' : 'Error' }}
        </h2>
      </div>
      <div class="govuk-notification-banner__content">
        <p class="govuk-notification-banner__heading">{{ notification.message }}</p>
      </div>
    </div>
  `,
  styles: [`
    :host { display: block; margin-bottom: 20px; }
  `]
})
export class NotificationComponent {
  private notificationService = inject(NotificationService);
  notification$ = this.notificationService.notification$;
}
