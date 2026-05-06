import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

export type BadgeStatus = 'running' | 'idle' | 'stopped' | 'offline' | 'active' | 'inactive' | 'pending' | 'completed' | 'cancelled' | 'on_trip' | string;

@Component({
  selector: 'app-status-badge',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <span class="status-badge" [class]="status">
      <span class="dot"></span>
      {{ label || status }}
    </span>
  `,
  styles: [`
    :host { display: inline-flex; }
    .status-badge {
      display: inline-flex;
      align-items: center;
      gap: 5px;
      padding: 2px 10px;
      border-radius: 9999px;
      font-size: 11px;
      font-weight: 500;
      text-transform: capitalize;
    }
    .dot {
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: currentColor;
    }
  `]
})
export class StatusBadgeComponent {
  @Input() status: BadgeStatus = 'offline';
  @Input() label?: string;
}
