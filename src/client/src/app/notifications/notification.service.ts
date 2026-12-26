import { Injectable, signal } from '@angular/core';

export interface Notification {
  type: 'success' | 'error';
  message: string;
}

@Injectable({
  providedIn: 'root'
})
export class NotificationService {
  notification = signal<Notification | null>(null);

  show(type: 'success' | 'error', message: string) {
    this.notification.set({ type, message });
  }

  clear() {
    this.notification.set(null);
  }
}
