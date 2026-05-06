import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSkeletonModule } from 'ng-zorro-antd/skeleton';

@Component({
  selector: 'app-stat-card',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NzCardModule, NzIconModule, NzSkeletonModule],
  template: `
    <nz-card class="stat-card" [class.card-hover]="hoverable">
      @if (loading) {
        <nz-skeleton [nzActive]="true" [nzParagraph]="{ rows: 2 }"></nz-skeleton>
      } @else {
        <div class="stat-card__inner">
          <div class="stat-card__icon" [class]="'gradient-' + color">
            <span nz-icon [nzType]="icon" nzTheme="outline"></span>
          </div>
          <div class="stat-card__content">
            <div class="stat-card__value">{{ value }}</div>
            <div class="stat-card__label">{{ label }}</div>
            @if (trend !== undefined) {
              <div class="stat-card__trend" [class.positive]="trend >= 0" [class.negative]="trend < 0">
                <span nz-icon [nzType]="trend >= 0 ? 'rise' : 'fall'"></span>
                {{ trend >= 0 ? '+' : '' }}{{ trend }}%
                @if (trendLabel) {
                  <span class="trend-period"> {{ trendLabel }}</span>
                }
              </div>
            }
          </div>
        </div>
      }
    </nz-card>
  `,
  styleUrls: ['./stat-card.component.scss']
})
export class StatCardComponent {
  @Input() label = '';
  @Input() value: string | number = '';
  @Input() icon = 'dashboard';
  @Input() color: 'primary' | 'success' | 'warning' | 'danger' | 'info' = 'primary';
  @Input() trend?: number;
  @Input() trendLabel?: string;
  @Input() loading = false;
  @Input() hoverable = false;
}
