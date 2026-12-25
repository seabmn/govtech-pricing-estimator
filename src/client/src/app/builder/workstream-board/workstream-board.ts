import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DragDropModule } from '@angular/cdk/drag-drop';
import { PricingStateService } from '../../pricing-state.service';

@Component({
  selector: 'app-workstream-board',
  standalone: true,
  imports: [CommonModule, FormsModule, DragDropModule],
  templateUrl: './workstream-board.html',
  styleUrl: './workstream-board.scss'
})
export class WorkstreamBoardComponent {
  readonly state = inject(PricingStateService);
}
