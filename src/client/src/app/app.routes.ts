import { Routes } from '@angular/router';
import { BuilderComponent } from './builder/builder';
import { EstimatesComponent } from './estimates/estimates';
import { RateCardComponent } from './rate-card/rate-card';

export const routes: Routes = [
  { path: 'builder', component: BuilderComponent },
  { path: 'estimates', component: EstimatesComponent },
  { path: 'rate-card', component: RateCardComponent },
  { path: '', redirectTo: 'builder', pathMatch: 'full' },
  { path: '**', redirectTo: 'builder' }
];
