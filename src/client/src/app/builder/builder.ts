import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DragDropModule } from '@angular/cdk/drag-drop';
import { PricingStateService } from '../pricing-state.service';

@Component({
  selector: 'app-builder',
  standalone: true,
  imports: [CommonModule, FormsModule, DragDropModule],
  templateUrl: './builder.html',
  styleUrl: './builder.scss'
})
export class BuilderComponent {
  readonly state = inject(PricingStateService);
}
