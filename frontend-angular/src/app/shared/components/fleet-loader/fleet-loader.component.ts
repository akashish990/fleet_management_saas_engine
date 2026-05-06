import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzSpinModule } from 'ng-zorro-antd/spin';

@Component({
  selector: 'app-loader',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NzSpinModule],
  template: `
    <div class="loader-container" [class.full-page]="fullPage" [class.overlay]="overlay">
      <nz-spin [nzSize]="size" [nzTip]="tip"></nz-spin>
    </div>
  `,
  styles: [`
    .loader-container {
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 48px;
    }
    .full-page {
      position: fixed;
      inset: 0;
      background: rgba(255,255,255,0.85);
      z-index: 9999;
      padding: 0;
    }
    .overlay {
      position: absolute;
      inset: 0;
      background: rgba(255,255,255,0.75);
      z-index: 10;
      padding: 0;
    }
  `]
})
export class LoaderComponent {
  @Input() size: 'small' | 'default' | 'large' = 'default';
  @Input() tip = 'Loading...';
  @Input() fullPage = false;
  @Input() overlay = false;
}
