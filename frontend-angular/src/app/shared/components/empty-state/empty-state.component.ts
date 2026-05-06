import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';

@Component({
  selector: 'app-empty-state',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NzEmptyModule, NzButtonModule, NzIconModule],
  template: `
    <div class="empty-state">
      <nz-empty
        [nzDescription]="description"
        [nzNotFoundImage]="image || 'simple'">
      </nz-empty>
      @if (actionLabel) {
        <button nz-button nzType="primary" (click)="onAction()">
          @if (actionIcon) {
            <span nz-icon [nzType]="actionIcon"></span>
          }
          {{ actionLabel }}
        </button>
      }
    </div>
  `,
  styles: [`
    .empty-state {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 48px 24px;
      gap: 16px;
    }
  `]
})
export class EmptyStateComponent {
  @Input() description = 'No data found';
  @Input() image?: string;
  @Input() actionLabel?: string;
  @Input() actionIcon?: string;
  @Input() onActionFn?: () => void;

  onAction(): void {
    this.onActionFn?.();
  }
}
