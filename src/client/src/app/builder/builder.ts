import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DragDropModule } from '@angular/cdk/drag-drop';
import { PricingStateService } from '../pricing-state.service';
import { RolePaletteComponent } from './role-palette/role-palette';
import { WorkstreamBoardComponent } from './workstream-board/workstream-board';
import { CostSummaryComponent } from './cost-summary/cost-summary';

@Component({
  selector: 'app-builder',
  standalone: true,
  imports: [
    CommonModule, 
    FormsModule, 
    DragDropModule,
    RolePaletteComponent,
    WorkstreamBoardComponent,
    CostSummaryComponent
  ],
  templateUrl: './builder.html',
  styleUrl: './builder.scss'
})
export class BuilderComponent {
  readonly state = inject(PricingStateService);
}
