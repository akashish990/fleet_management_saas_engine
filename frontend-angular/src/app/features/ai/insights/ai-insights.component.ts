import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { AiService, AIInsight } from '@core/services/ai.service';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-ai-insights',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, NzTagModule, NzButtonModule, NzIconModule,
    NzEmptyModule, NzSpinModule, NzPopconfirmModule
  ],
  templateUrl: './ai-insights.component.html',
  styleUrls: ['./ai-insights.component.scss']
})
export class AiInsightsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly aiService = inject(AiService);
  private readonly message = inject(NzMessageService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  insights = signal<AIInsight[]>([]);
  loading = signal(true);
  generating = signal(false);
  activeView = signal<'board' | 'list'>('board');

  summary = computed(() => {
    const items = this.insights();
    return {
      critical: items.filter(i => i.severity?.toLowerCase() === 'critical').length,
      high: items.filter(i => i.severity?.toLowerCase() === 'high').length,
      medium: items.filter(i => i.severity?.toLowerCase() === 'medium').length,
      low: items.filter(i => !i.severity || ['low', 'info'].includes(i.severity.toLowerCase())).length,
    };
  });

  ngOnInit(): void { this.load(); }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  load(): void {
    this.loading.set(true);
    this.aiService.getInsights().subscribe({
      next: r => { this.insights.set(r.filter(i => !i.is_dismissed)); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  generate(): void {
    this.generating.set(true);
    this.aiService.generateInsights().subscribe({
      next: () => { this.message.success('Insights generated successfully'); this.generating.set(false); this.load(); },
      error: () => { this.message.error('Failed to generate insights'); this.generating.set(false); }
    });
  }

  dismiss(id: number): void {
    this.aiService.dismissInsight(id).subscribe({
      next: () => { this.message.success('Insight dismissed'); this.load(); },
      error: () => this.message.error('Failed to dismiss insight')
    });
  }

  severityColor(s?: string): string {
    const m: Record<string, string> = { critical: 'error', high: 'warning', medium: 'processing', low: 'success', info: 'default' };
    return m[s?.toLowerCase() || ''] ?? 'default';
  }

  typeIcon(type: string): string {
    const m: Record<string, string> = {
      speeding: 'thunderbolt', fuel: 'fire', maintenance: 'tool',
      idle: 'clock-circle', route: 'environment', driver: 'team',
      vehicle_inactive: 'car', maintenance_due: 'tool', harsh_driving: 'alert',
      fuel_anomaly: 'experiment', idle_excess: 'clock-circle'
    };
    return m[type?.toLowerCase()] ?? 'bulb';
  }
}
