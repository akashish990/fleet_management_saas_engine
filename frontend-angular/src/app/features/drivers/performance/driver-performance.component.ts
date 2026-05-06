import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzGridModule } from 'ng-zorro-antd/grid';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzProgressModule } from 'ng-zorro-antd/progress';
import { NzStatisticModule } from 'ng-zorro-antd/statistic';
import { NzMessageService } from 'ng-zorro-antd/message';
import { FormsModule } from '@angular/forms';
import { DriverService } from '@core/services/driver.service';
import { ReportService } from '@core/services/report.service';
import { Driver, DriverPerformance } from '@core/models/driver.model';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-driver-performance',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzCardModule, NzGridModule, NzTableModule, NzSelectModule,
    NzDatePickerModule, NzButtonModule, NzIconModule, NzTagModule, NzProgressModule, NzStatisticModule
  ],
  templateUrl: './driver-performance.component.html',
  styleUrls: ['./driver-performance.component.scss']
})
export class DriverPerformanceComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly driverService = inject(DriverService);
  private readonly reportService = inject(ReportService);
  private readonly message = inject(NzMessageService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  drivers = signal<Driver[]>([]);
  scores = signal<DriverPerformance[]>([]);
  performance = signal<DriverPerformance | null>(null);
  selectedDriverId = signal<number | null>(null);
  loading = signal(false);
  dateRange = signal<[Date, Date]>([new Date(Date.now() - 30 * 86400000), new Date()]);

  ngOnInit(): void {
    this.driverService.list({ page_size: 200 }).subscribe({ next: r => this.drivers.set(r.data) });
    this.loadAll();
  }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  loadAll(): void {
    this.loading.set(true);
    this.reportService.getDriverPerformance().subscribe({
      next: rows => { this.scores.set(rows); this.performance.set(rows[0] || null); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  load(): void {
    const driverId = this.selectedDriverId();
    if (!driverId) { this.loadAll(); return; }
    this.loading.set(true);
    const [from, to] = this.dateRange();
    this.driverService.getPerformance(driverId, {
      date_from: from.toISOString(),
      date_to: to.toISOString()
    }).subscribe({
      next: p => { this.performance.set(p); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  scoreOf(p: DriverPerformance | null): number {
    return p?.score ?? p?.overall_score ?? 0;
  }

  distanceOf(p: DriverPerformance): number {
    return p.total_distance_m != null ? p.total_distance_m / 1000 : (p.total_distance ?? 0);
  }

  avgSpeedOf(p: DriverPerformance): number {
    return p.avg_speed_kmh ?? p.avg_speed ?? 0;
  }

  harshBrakeOf(p: DriverPerformance): number {
    return p.harsh_brake_count ?? p.harsh_braking ?? 0;
  }

  overspeedOf(p: DriverPerformance): number {
    return p.overspeed_count ?? p.overspeeding ?? 0;
  }

  scoreColor(score: number): string {
    if (score >= 80) return '#10B981';
    if (score >= 60) return '#F59E0B';
    return '#EF4444';
  }

  gradeTag(score: number): string {
    if (score >= 90) return 'A+';
    if (score >= 80) return 'A';
    if (score >= 70) return 'B';
    if (score >= 60) return 'C';
    return 'D';
  }

  gradeColor(score: number): string {
    if (score >= 80) return 'green';
    if (score >= 60) return 'gold';
    return 'red';
  }
}
