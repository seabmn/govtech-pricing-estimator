import { Component, OnInit, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterOutlet, RouterLink, RouterLinkActive } from '@angular/router';
import { PricingStateService } from './pricing-state.service';
import { SupportedLocale } from './i18n';
import { NotificationComponent } from './notifications/notification.component';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterOutlet, RouterLink, RouterLinkActive, NotificationComponent],
  templateUrl: './app.html',
  styleUrl: './app.scss'
})
export class App implements OnInit {
  readonly state = inject(PricingStateService);
  readonly mobileNavOpen = signal<boolean>(false);

  ngOnInit() {
    if (typeof document !== 'undefined') {
      document.documentElement.lang = this.state.currentLocale();
    }
    this.state.loadRoles();
    this.state.loadWorkstreams();
    this.state.loadEstimates();
    this.state.loadPersonas();
  }

  toggleMobileNav() {
    this.mobileNavOpen.update(v => !v);
  }

  closeMobileNav() {
    this.mobileNavOpen.set(false);
  }

  setLocale(locale: SupportedLocale) {
    this.state.setLocale(locale);
  }
}
