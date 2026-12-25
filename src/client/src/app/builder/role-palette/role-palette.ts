import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DragDropModule } from '@angular/cdk/drag-drop';
import { PricingStateService } from '../../pricing-state.service';

@Component({
  selector: 'app-role-palette',
  standalone: true,
  imports: [CommonModule, FormsModule, DragDropModule],
  templateUrl: './role-palette.html',
  styleUrl: './role-palette.scss'
})
export class RolePaletteComponent {
  readonly state = inject(PricingStateService);
}
