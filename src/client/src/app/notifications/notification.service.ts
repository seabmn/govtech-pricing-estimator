import { Injectable, signal, inject } from '@angular/core';
import { Router, NavigationEnd } from '@angular/router';
import { filter } from 'rxjs';

export interface Notification {
  type: 'success' | 'error' | 'warning';
  messageKey: string;
  detail?: string;
}

@Injectable({
  providedIn: 'root'
})
export class NotificationService {
  private router = inject(Router);
  notification = signal<Notification | null>(null);

  constructor() {
    this.router.events.pipe(
      filter(e => e instanceof NavigationEnd)
    ).subscribe(() => {
      this.clear();
    });
  }

  show(type: 'success' | 'error' | 'warning', messageKey: string, detail?: string) {
    this.notification.set({ type, messageKey, detail });
  }

  clear() {
    this.notification.set(null);
  }

  clearSuccess() {
    if (this.notification()?.type === 'success') {
      this.clear();
    }
  }
}
