import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, computed, OnDestroy, OnInit, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { AiService } from '@core/services/ai.service';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../../layout/page-header/page-header.service';

interface SmartInsightItem {
  id?: number;
  title: string;
  priority: string;
  category: string;
  insight: string;
  impact: string;
  recommendation: string;
  relatedVehicleName?: string;
}

@Component({
  selector: 'app-smart-insights',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzSelectModule, NzDatePickerModule,
    NzButtonModule, NzIconModule, NzSpinModule, NzTagModule, NzEmptyModule, NzAlertModule
  ],
  templateUrl: './smart-insights.component.html',
  styleUrls: ['./smart-insights.component.scss']
})
export class SmartInsightsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly ai = inject(AiService);
  private readonly vehicleService = inject(VehicleService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  data = signal<SmartInsightItem[]>([]);
  apiSummary = signal<Record<string, number>>({});
  activeView = signal<'overview' | 'recommendations'>('overview');
  vehicles = signal<Vehicle[]>([]);
  activePreset = signal('7d');
  dateRange = signal<[Date, Date]>(this.last7Days());
  selectedVehicle = signal<number | null>(null);
  selectedPriority = signal<string | null>(null);
  selectedCategory = signal<string | null>(null);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  presets = [
    { key: '1d', label: 'Today' },
    { key: '7d', label: '7 Days' },
    { key: '30d', label: '30 Days' },
  ];

  priorities = ['Critical', 'High', 'Medium', 'Low'];
  categories = ['Driver Intelligence', 'Risk & Anomalies', 'Fuel Efficiency', 'Fleet Utilization'];

  summary = computed(() => {
    const items = this.data();
    const server = this.apiSummary();
    if (Object.keys(server).length) {
      return {
        critical: server['criticalInsights'] ?? 0,
        costSavings: server['costSavingOpportunities'] ?? 0,
        safetyRisks: server['safetyRisks'] ?? 0,
        operational: server['operationalRecommendations'] ?? 0,
      };
    }
    return {
      critical: items.filter(i => i.priority === 'Critical').length,
      costSavings: items.filter(i => i.category === 'Fuel Efficiency').length,
      safetyRisks: items.filter(i => i.category === 'Risk & Anomalies' || i.category === 'Driver Intelligence').length,
      operational: items.filter(i => i.category === 'Fleet Utilization').length,
    };
  });

  filtered = computed(() => {
    let items = this.data();
    if (this.selectedPriority()) items = items.filter(i => i.priority === this.selectedPriority());
    if (this.selectedCategory()) items = items.filter(i => i.category === this.selectedCategory());
    if (this.selectedVehicle()) {
      const vid = this.selectedVehicle();
      const vName = this.vehicles().find(v => v.id === vid)?.name;
      if (vName) items = items.filter(i => i.relatedVehicleName === vName);
    }
    return items;
  });

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe(r => this.vehicles.set(r.data));
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = { date_from: this.fmt(from), date_to: this.fmt(to) };
    if (this.selectedVehicle()) params['vehicle_id'] = this.selectedVehicle();
    if (this.selectedPriority()) params['priority'] = this.selectedPriority();
    if (this.selectedCategory()) params['category'] = this.selectedCategory();
    this.ai.getSmartInsights(params as never).subscribe({
      next: (res: unknown) => {
        const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown> | SmartInsightItem[];
        const arr: SmartInsightItem[] = Array.isArray(payload)
          ? payload
          : ((payload as Record<string, unknown>)?.['insights'] as SmartInsightItem[]) ?? [];
        this.apiSummary.set((!Array.isArray(payload) && ((payload as Record<string, unknown>)?.['summary'] as Record<string, number>)) || {});
        this.data.set(arr);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  setPreset(p: string): void {
    this.activePreset.set(p);
    const from = new Date(), to = new Date();
    to.setHours(23, 59, 59, 999);
    if (p === '1d') from.setHours(0, 0, 0, 0);
    else if (p === '7d') { from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0); }
    else if (p === '30d') { from.setDate(from.getDate() - 29); from.setHours(0, 0, 0, 0); }
    this.dateRange.set([from, to]);
    this.load();
  }

  onRangeChange(r: [Date, Date] | null): void {
    if (r) { this.dateRange.set(r); this.activePreset.set(''); this.load(); }
  }

  priorityColor(p: string): string {
    const m: Record<string, string> = { Critical: 'error', High: 'warning', Medium: 'processing', Low: 'default' };
    return m[p] ?? 'default';
  }

  priorityBg(p: string): string {
    const m: Record<string, string> = { Critical: '#fef2f2', High: '#fff7ed', Medium: '#eff6ff', Low: '#f8fafc' };
    return m[p] ?? '#f8fafc';
  }

  priorityBorder(p: string): string {
    const m: Record<string, string> = { Critical: '#fecaca', High: '#fed7aa', Medium: '#bfdbfe', Low: '#e2e8f0' };
    return m[p] ?? '#e2e8f0';
  }

  categoryIcon(c: string): string {
    const m: Record<string, string> = {
      'Driver Intelligence': 'user', 'Risk & Anomalies': 'alert',
      'Fuel Efficiency': 'thunderbolt', 'Fleet Utilization': 'pie-chart'
    };
    return m[c] ?? 'bulb';
  }

  private last7Days(): [Date, Date] {
    const from = new Date(); from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0);
    const to = new Date(); to.setHours(23, 59, 59, 999);
    return [from, to];
  }

  private fmt(d: Date): string {
    return d.toISOString().replace('T', ' ').slice(0, 19);
  }
}
