import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzProgressModule } from 'ng-zorro-antd/progress';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NgxEchartsDirective } from 'ngx-echarts';
import type { EChartsOption } from 'echarts';
import { ReportService } from '@core/services/report.service';
import { DriverService } from '@core/services/driver.service';
import { ScorecardData } from '@core/models/report.model';
import { Driver } from '@core/models/driver.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-scorecard',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, FormsModule, NzButtonModule, NzIconModule,
    NzFormModule, NzDatePickerModule, NzTableModule, NzTagModule, NzEmptyModule,
    NzSpinModule, NzProgressModule, NzSelectModule, NgxEchartsDirective
  ],
  templateUrl: './scorecard.component.html',
  styleUrls: ['./scorecard.component.scss']
})
export class ScorecardComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly reportService = inject(ReportService);
  private readonly driverService = inject(DriverService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  drivers = signal<Driver[]>([]);
  scorecards = signal<ScorecardData[]>([]);
  loading = signal(false);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  filterForm: FormGroup = this.fb.group({
    date_from: [null, [Validators.required]],
    date_to:   [null, [Validators.required]],
    driver_id: [null],
  });

  avgScore = computed(() => {
    const c = this.scorecards();
    return c.length ? Math.round(c.reduce((s, x) => s + x.score, 0) / c.length) : 0;
  });

  safetyScore = computed(() => {
    const c = this.scorecards();
    if (!c.length) return 0;
    const harshs = c.reduce((s, x) => s + x.harsh_braking + x.harsh_acceleration, 0);
    const trips = c.reduce((s, x) => s + x.total_trips, 0);
    if (!trips) return 100;
    return Math.max(0, Math.round(100 - (harshs / trips) * 10));
  });

  topDriver = computed(() => {
    const c = this.scorecards();
    return c.length ? c.reduce((best, x) => x.score > best.score ? x : best, c[0]) : null;
  });

  sorted = computed(() => [...this.scorecards()].sort((a, b) => b.score - a.score));

  scoreChartOptions = computed<EChartsOption>(() => {
    const top10 = this.sorted().slice(0, 10);
    return {
      grid: { left: 132, right: 28, top: 16, bottom: 30 },
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      xAxis: {
        type: 'value',
        min: 0,
        max: 100,
        axisLabel: { color: '#94a3b8', fontSize: 11 },
        splitLine: { lineStyle: { color: 'rgba(148,163,184,0.16)' } }
      },
      yAxis: {
        type: 'category',
        data: top10.map(d => d.driver_name),
        inverse: true,
        axisLabel: { color: '#475569', fontSize: 11, fontWeight: 700 },
        axisLine: { show: false },
        axisTick: { show: false }
      },
      series: [{
        name: 'Performance Score',
        type: 'bar',
        data: top10.map(d => ({
          value: Math.round(d.score ?? 0),
          itemStyle: { color: this.scoreColor(d.score ?? 0) }
        })),
        barMaxWidth: 22,
        itemStyle: { borderRadius: [0, 8, 8, 0] },
        label: { show: true, position: 'right', color: '#64748b', fontWeight: 800 }
      }]
    };
  });

  ngOnInit(): void {
    this.driverService.list({ per_page: 200 } as never).subscribe({ next: r => this.drivers.set(r.data) });
    const to = new Date(); const from = new Date();
    from.setDate(from.getDate() - 30);
    this.filterForm.patchValue({ date_from: from, date_to: to });
    this.generate();
  }

  generate(): void {
    if (this.filterForm.invalid) { this.filterForm.markAllAsTouched(); return; }
    this.loading.set(true);
    const f = this.filterForm.value;
    const params: Parameters<ReportService['getScorecard']>[0] = {
      date_from: this.fmt(f.date_from),
      date_to:   this.fmt(f.date_to),
    };
    if (f.driver_id) params.driver_id = f.driver_id;
    this.reportService.getScorecard(params).subscribe({
      next: data => { this.scorecards.set(data); this.loading.set(false); },
      error: err => { this.message.error(err?.error?.message || 'Failed to load scorecard'); this.loading.set(false); }
    });
  }

  gradeColor(g: string): string {
    const m: Record<string, string> = { A: 'success', B: 'processing', C: 'warning', D: 'error', F: 'error' };
    return m[g] ?? 'default';
  }

  scoreColor(s: number): string {
    return s >= 80 ? '#22c55e' : s >= 60 ? '#6366f1' : s >= 40 ? '#f59e0b' : '#ef4444';
  }

  scoreStatus(s: number): 'success' | 'normal' | 'exception' {
    return s >= 80 ? 'success' : s >= 60 ? 'normal' : 'exception';
  }

  rankBg(i: number): string {
    if (i === 0) return '#ffd700';
    if (i === 1) return '#c0c0c0';
    if (i === 2) return '#cd7f32';
    return '#e2e8f0';
  }

  private fmt(d: Date | null): string {
    if (!d) return '';
    return d.toISOString().split('T')[0];
  }
}
