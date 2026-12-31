import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';
import { NotificationService } from '../notifications/notification.service';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-raci',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './raci.html',
  styleUrl: './raci.scss'
})
export class RaciComponent {
  private http = inject(HttpClient);
  private notificationService = inject(NotificationService);
  private pricingState = inject(PricingStateService);

  async save() {
    const estimateId = this.pricingState.currentEstimateId() || 'E-001';
    // Dummy payload
    const payload = { sortOrder: '1,2,3,4,5' };
    
    this.http.put(`/api/estimates/${estimateId}/raci`, payload).subscribe({
      next: () => {
        this.notificationService.show('success', 'RACI Matrix persisted successfully');
      },
      error: (err) => {
        if (err.status === 403) {
          this.notificationService.show('warning', 'You do not have permission to modify this RACI matrix.');
        } else {
          this.notificationService.show('error', 'Error saving RACI matrix');
        }
      }
    });
  }
}
