import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { Store } from '@ngrx/store';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { ReportService } from '@core/services/report.service';
import { VehicleService } from '@core/services/vehicle.service';
import { DriverService } from '@core/services/driver.service';
import { AdminService } from '@core/services/admin.service';
import { selectCurrentUser } from '@core/store/auth/auth.selectors';
import { ReportType } from '@core/models/report.model';
import { Vehicle } from '@core/models/vehicle.model';
import { Driver } from '@core/models/driver.model';
import { User } from '@core/models/user.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';
import pdfMake from 'pdfmake/build/pdfmake';
import pdfFonts from 'pdfmake/build/vfs_fonts';
import type { Content, TDocumentDefinitions, TableCell } from 'pdfmake/interfaces';
import {
  AlignmentType, BorderStyle, Document, HeadingLevel, Packer, PageOrientation,
  Paragraph, Table, TableCell as DocxTableCell, TableRow, TextRun, WidthType
} from 'docx';

(pdfMake as unknown as { vfs: Record<string, string> }).vfs =
  ((pdfFonts as unknown as { pdfMake?: { vfs: Record<string, string> }; vfs?: Record<string, string> }).pdfMake?.vfs
    || (pdfFonts as unknown as { vfs: Record<string, string> }).vfs);

type ParamType = 'vehicle' | 'driver' | 'dateRange' | 'alertType';

interface ReportColumn {
  title: string;
  dataIndex: string;
}

interface ReportDef {
  value: ReportType;
  label: string;
  description: string;
  icon: string;
  category: string;
  params: ParamType[];
  columns: ReportColumn[];
}

interface ReportCategory {
  key: string;
  label: string;
  icon: string;
  color: string;
}

interface ExportMeta {
  report: string;
  generatedAt: string;
  generatedBy: string;
  dateRange: string;
  vehicle: string;
  driver: string;
  category: string;
  reportKey: string;
}

@Component({
  selector: 'app-reports',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, FormsModule, NzButtonModule, NzIconModule,
    NzFormModule, NzSelectModule, NzDatePickerModule, NzTableModule, NzTagModule,
    NzEmptyModule, NzSpinModule, NzModalModule, NzToolTipModule
  ],
  templateUrl: './reports.component.html',
  styleUrls: ['./reports.component.scss']
})
export class ReportsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly reportService = inject(ReportService);
  private readonly vehicleService = inject(VehicleService);
  private readonly driverService = inject(DriverService);
  private readonly adminService = inject(AdminService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly store = inject(Store);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  readonly currentUser = this.store.selectSignal(selectCurrentUser);

  vehicles = signal<Vehicle[]>([]);
  drivers = signal<Driver[]>([]);
  users = signal<User[]>([]);
  rows = signal<Record<string, unknown>[]>([]);
  history = signal<Record<string, { generated_at: string; row_count: number }>>({});
  loading = signal(false);
  exporting = signal(false);
  modalVisible = signal(false);
  selectedReport = signal<ReportDef | null>(null);
  activeCategory = signal('Vehicle');
  filterUserId = signal<string>('');

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  generateForm: FormGroup = this.fb.group({
    date_from: [null],
    date_to: [null],
    vehicle_id: [null],
    driver_id: [null],
    alert_type: [null],
  });

  readonly categories: ReportCategory[] = [
    { key: 'Vehicle', label: 'Vehicle', icon: 'car', color: '#2563eb' },
    { key: 'Trip', label: 'Trip', icon: 'compass', color: '#0f766e' },
    { key: 'Driver', label: 'Driver', icon: 'team', color: '#16a34a' },
    { key: 'Geofence', label: 'Geofence', icon: 'environment', color: '#7c3aed' },
    { key: 'Expense & Maintenance', label: 'Expense & Maintenance', icon: 'tool', color: '#d97706' },
    { key: 'Documents & Alerts', label: 'Documents & Alerts', icon: 'warning', color: '#dc2626' },
  ];

  readonly alertTypes = ['overspeed', 'idle', 'geofence_enter', 'geofence_exit', 'harsh_brake', 'harsh_accel', 'sos', 'low_battery'];

  readonly reportDefs: ReportDef[] = [
    this.def('vehicle-summary', 'Vehicle Summary', 'Fleet-level vehicle distance, running time, idle time, fuel, trips, speed, and overspeed count.', 'bar-chart', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Distance (km)', 'distance_km'], ['Running (h)', 'running_time_h'], ['Idle (h)', 'idle_time_h'], ['Fuel (L)', 'fuel_consumed_l'], ['Trips', 'trips_count'], ['Avg Speed', 'avg_speed_kmh'], ['Max Speed', 'max_speed_kmh'], ['Overspeed', 'overspeed_count']
    ]),
    this.def('vehicle-movement', 'Vehicle Movement', 'Trip-by-trip vehicle movement with route endpoints, distance, duration, and speed metrics.', 'environment', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Driver', 'driver_name'], ['Start Time', 'start_time'], ['End Time', 'end_time'], ['Start Address', 'start_address'], ['End Address', 'end_address'], ['Distance (km)', 'distance_km'], ['Duration (h)', 'duration_h'], ['Avg Speed', 'avg_speed_kmh'], ['Max Speed', 'max_speed_kmh']
    ]),
    this.def('vehicle-movement-summary', 'Vehicle Movement Summary', 'Aggregated movement totals per vehicle across the selected period.', 'rise', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Total Trips', 'total_trips'], ['Total Distance (km)', 'total_distance_km'], ['Running (h)', 'total_running_h'], ['Idle (h)', 'total_idle_h'], ['Max Speed', 'max_speed_kmh'], ['Avg Speed', 'avg_speed_kmh'], ['Overspeed', 'overspeed_count']
    ]),
    this.def('ignition-instances', 'Ignition Instances', 'Ignition on/off cycles with duration, distance, and starting location.', 'poweroff', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Ignition ON', 'ignition_on_time'], ['Ignition OFF', 'ignition_off_time'], ['Duration (h)', 'duration_h'], ['Distance (km)', 'distance_km'], ['Start Address', 'start_address']
    ]),
    this.def('idling', 'Idling Report', 'Daily idle time summary with event counts for each vehicle.', 'clock-circle', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Date', 'date'], ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Total Idle (h)', 'total_idle_time_h'], ['Idle Events', 'idle_trips_count']
    ]),
    this.def('idling-instances', 'Idling Instances', 'Individual idle alerts with duration, location, and severity.', 'pause-circle', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Alert Time', 'alert_time'], ['Duration (min)', 'duration_min'], ['Location', 'location'], ['Severity', 'severity']
    ]),
    this.def('idling-on-trips', 'Idling on Trips', 'Idle events that happened while a trip was active.', 'dashboard', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Alert Time', 'alert_time'], ['Idle (min)', 'idle_time_min'], ['Trip Start', 'trip_start'], ['Trip End', 'trip_end']
    ]),
    this.def('stoppage-instances', 'Stoppage Instances', 'Stop and resume events with duration and location.', 'minus-circle', 'Vehicle', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Stop Time', 'stop_time'], ['Resume Time', 'resume_time'], ['Duration (min)', 'duration_min'], ['Location', 'location']
    ]),
    this.def('current-status', 'Current Movement Status', 'Live vehicle movement status, speed, driver, and last seen time.', 'aim', 'Vehicle', [], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Type', 'vehicle_type'], ['Status', 'status'], ['Speed (km/h)', 'speed_kmh'], ['Driver', 'driver_name'], ['Last Seen', 'last_seen']
    ]),
    this.def('completed-trips', 'Completed Trips', 'All completed trips with driver, vehicle, timestamps, distance, and speed.', 'check-circle', 'Trip', ['vehicle', 'dateRange'], [
      ['Vehicle', 'vehicle_name'], ['Driver', 'driver_name'], ['Start', 'start_timestamp'], ['End', 'end_timestamp'], ['Distance (m)', 'distance_m'], ['Avg Speed', 'avg_speed_kmh'], ['Max Speed', 'max_speed_kmh']
    ]),
    this.def('ongoing-trips', 'Ongoing Trips', 'Trips currently in progress.', 'play-circle', 'Trip', ['vehicle'], [
      ['Vehicle', 'vehicle_name'], ['Driver', 'driver_name'], ['Start', 'start_timestamp'], ['Distance (m)', 'distance_m'], ['Status', 'status']
    ]),
    this.def('trip-performance', 'Trip Performance', 'Completed trip behavior metrics including overspeed, harsh events, idle, and fuel.', 'thunderbolt', 'Trip', ['vehicle', 'driver', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Driver', 'driver_name'], ['Start', 'start_time'], ['Distance (km)', 'distance_km'], ['Avg Speed', 'avg_speed_kmh'], ['Max Speed', 'max_speed_kmh'], ['Overspeed', 'overspeed_count'], ['Harsh Brake', 'harsh_brake_count'], ['Harsh Accel', 'harsh_accel_count'], ['Idle (h)', 'idle_time_h'], ['Fuel (L)', 'fuel_consumed_l']
    ]),
    this.def('daily-distance', 'Daily Distance', 'Distance traveled per vehicle per day with trips and running hours.', 'line-chart', 'Trip', ['vehicle', 'dateRange'], [
      ['Date', 'date'], ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Distance (km)', 'distance_km'], ['Trips', 'trips_count'], ['Running (h)', 'running_time_h']
    ]),
    this.def('time-interval-distance', 'Time Interval Distance', 'Distance and average speed bucketed by time interval.', 'field-time', 'Trip', ['vehicle', 'dateRange'], [
      ['Period Start', 'period_start'], ['Period End', 'period_end'], ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Distance (km)', 'distance_km'], ['Avg Speed', 'avg_speed_kmh']
    ]),
    this.def('speed-range-distance', 'Speed Range Distance', 'Distance grouped by speed bands for vehicle utilization analysis.', 'dashboard', 'Trip', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Speed Range', 'speed_range'], ['Distance (km)', 'distance_km'], ['Duration (h)', 'duration_h']
    ]),
    this.def('driver-activity', 'Driver Activity', 'Driver trip activity, distance, hours, and behavior events.', 'user', 'Driver', ['driver', 'dateRange'], [
      ['Driver', 'driver_name'], ['Trips', 'trips_count'], ['Distance (km)', 'distance_km'], ['Driving (h)', 'driving_time_h'], ['Idle (h)', 'idle_time_h'], ['Overspeed', 'overspeed_count'], ['Harsh Events', 'harsh_events_count']
    ]),
    this.def('driver-scorecard', 'Driver Scorecard', 'Ranked driver scorecard with safety and efficiency performance.', 'trophy', 'Driver', ['driver', 'dateRange'], [
      ['Driver', 'driver_name'], ['Overall', 'overall_score'], ['Safety', 'safety_score'], ['Efficiency', 'efficiency_score'], ['Trips', 'total_trips'], ['Distance', 'total_distance_km'], ['Harsh Brake', 'harsh_brake_count'], ['Harsh Accel', 'harsh_accel_count']
    ]),
    this.def('movement-by-geofence', 'Movement by Geofence', 'Vehicle movement grouped by geofence zones.', 'environment', 'Geofence', ['vehicle', 'dateRange'], [
      ['Geofence', 'geofence_name'], ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Entries', 'entry_count'], ['Exits', 'exit_count'], ['Time Inside (h)', 'time_inside_h'], ['Distance (km)', 'distance_km']
    ]),
    this.def('geofence-trip-count', 'Geofence Trip Count', 'Trip count and travel volume by geofence.', 'border', 'Geofence', ['dateRange'], [
      ['Geofence', 'geofence_name'], ['Trips', 'trip_count'], ['Vehicles', 'vehicle_count'], ['Distance (km)', 'distance_km']
    ]),
    this.def('expense-report', 'Expense Report', 'Fleet expense summary by vehicle, vendor, and category.', 'dollar', 'Expense & Maintenance', ['vehicle', 'dateRange'], [
      ['Date', 'date'], ['Vehicle No.', 'vehicle_number'], ['Category', 'category'], ['Vendor', 'vendor_name'], ['Amount', 'amount'], ['Currency', 'currency'], ['Notes', 'notes']
    ]),
    this.def('maintenance-completed', 'Maintenance Completed', 'Completed maintenance history and cost details.', 'tool', 'Expense & Maintenance', ['vehicle', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Service', 'service_type'], ['Completed At', 'completed_at'], ['Odometer', 'odometer'], ['Cost', 'cost'], ['Vendor', 'vendor_name']
    ]),
    this.def('alert-log', 'Alert Log', 'Triggered alert history by vehicle, type, severity, and read state.', 'warning', 'Documents & Alerts', ['vehicle', 'alertType', 'dateRange'], [
      ['Vehicle No.', 'vehicle_number'], ['Vehicle Name', 'vehicle_name'], ['Alert Type', 'alert_type'], ['Title', 'title'], ['Severity', 'severity'], ['Triggered At', 'triggered_at'], ['Read', 'is_read']
    ]),
    this.def('document-detail', 'Document Detail', 'Fleet document details with expiry and active status.', 'file-text', 'Documents & Alerts', [], [
      ['Document Name', 'document_name'], ['Entity Type', 'entity_type'], ['Document Type', 'document_type'], ['Expiry Date', 'expiry_date'], ['Status', 'is_active']
    ]),
    this.def('immobilization-log', 'Immobilization Log', 'Remote immobilization command history and vehicle location.', 'lock', 'Documents & Alerts', ['dateRange'], [
      ['Date', 'date'], ['Vehicle No.', 'vehicle_number'], ['Type', 'type'], ['Status', 'status'], ['Requested By', 'requested_by'], ['Reason', 'reason'], ['Location', 'vehicle_location']
    ]),
    this.def('rotation-instances', 'Rotation Instances', 'Rotation/PTO sensor logs with direction, RPM, count, and timestamp.', 'sync', 'Documents & Alerts', ['vehicle', 'dateRange'], [
      ['Date', 'date'], ['Vehicle No.', 'vehicle_number'], ['Direction', 'direction'], ['Speed (RPM)', 'speed_rpm'], ['Rotations', 'rotations'], ['Timestamp', 'timestamp']
    ]),
  ];

  filteredReports = computed(() =>
    this.reportDefs.filter(r => r.category === this.activeCategory())
  );

  displayColumns = computed<ReportColumn[]>(() => {
    const report = this.selectedReport();
    const rows = this.rows();
    const base = report?.columns ?? [];
    const known = new Set(base.map(c => c.dataIndex));
    const extras = Object.keys(rows[0] ?? {})
      .filter(k => !known.has(k))
      .map(k => ({ title: this.titleize(k), dataIndex: k }));
    return [...base, ...extras];
  });

  isAdmin = computed(() => !!this.currentUser()?.is_admin);

  ngOnInit(): void {
    this.loadLookups();
    this.reportService.getHistory().subscribe({ next: h => this.history.set((h as Record<string, { generated_at: string; row_count: number }>)?.['data'] as never || h || {}) });
    const to = new Date(); const from = new Date();
    from.setDate(from.getDate() - 6);
    this.generateForm.patchValue({ date_from: from, date_to: to });
  }

  loadLookups(): void {
    const filter_user_id = this.filterUserId() || undefined;
    this.vehicleService.list({ page_size: 200, filter_user_id } as never).subscribe({ next: r => this.vehicles.set(r.data ?? []) });
    this.driverService.list({ page_size: 200, filter_user_id } as never).subscribe({ next: r => this.drivers.set(r.data ?? []) });
    if (this.isAdmin()) {
      this.adminService.listUsers({ page_size: 200 } as never).subscribe({ next: r => this.users.set((r.data ?? []).filter(u => !u.is_admin)) });
    }
  }

  onUserFilterChange(value: string | null): void {
    this.filterUserId.set(value || '');
    this.generateForm.patchValue({ vehicle_id: null, driver_id: null });
    this.loadLookups();
  }

  openModal(report: ReportDef): void {
    this.selectedReport.set(report);
    this.rows.set([]);
    this.modalVisible.set(true);
  }

  closeModal(): void {
    this.modalVisible.set(false);
    this.selectedReport.set(null);
    this.rows.set([]);
  }

  generate(): void {
    const report = this.selectedReport();
    if (!report) return;
    this.loading.set(true);
    const f = this.generateForm.value;
    const params: Record<string, string | number> = {};
    if (report.params.includes('dateRange')) {
      if (f.date_from) params['date_from'] = this.fmt(f.date_from);
      if (f.date_to) params['date_to'] = this.fmt(f.date_to);
    }
    if (report.params.includes('vehicle') && f.vehicle_id) params['vehicle_id'] = f.vehicle_id;
    if (report.params.includes('driver') && f.driver_id) params['driver_id'] = f.driver_id;
    if (report.params.includes('alertType') && f.alert_type) params['alert_type'] = f.alert_type;
    if (this.isAdmin() && this.filterUserId()) params['filter_user_id'] = this.filterUserId();

    this.reportService.getAdvancedReport(report.value, params).subscribe({
      next: res => {
        const rows = this.extractRows(res);
        this.rows.set(rows);
        this.reportService.recordHistory({ report_type: report.value, row_count: rows.length, parameters: params }).subscribe({ error: () => { } });
        this.loading.set(false);
      },
      error: err => { this.message.error(err?.error?.message || 'Failed to generate report'); this.loading.set(false); }
    });
  }

  exportCsv(): void {
    const report = this.selectedReport();
    const rows = this.rows();
    if (!report || !rows.length) return;
    this.exporting.set(true);
    const cols = this.displayColumns();
    const csv = [
      cols.map(c => this.csv(c.title)).join(','),
      ...rows.map(r => cols.map(c => this.csv(this.fmtCell(this.cellValue(r, c.dataIndex)))).join(','))
    ].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${report.value}-${this.fmt(new Date())}.csv`;
    a.click();
    URL.revokeObjectURL(url);
    this.exporting.set(false);
  }

  async exportPdf(): Promise<void> {
    const report = this.selectedReport();
    const rows = this.rows();
    if (!report || !rows.length) return;
    this.exporting.set(true);
    const cols = this.displayColumns();
    const meta = this.exportMeta(report);
    const widths = cols.map(() => `${100 / cols.length}%`);
    const body: TableCell[][] = [
      cols.map(c => ({ text: c.title, style: 'tableHeader' })),
      ...rows.map(r => cols.map(c => ({ text: this.fmtCell(this.cellValue(r, c.dataIndex)), style: 'tableCell' })))
    ];

    const doc: TDocumentDefinitions = {
      pageSize: 'A4',
      pageOrientation: 'landscape',
      pageMargins: [28, 36, 28, 36],
      info: { title: `${report.label} - FleetIQ`, author: 'FleetIQ' },
      footer: (currentPage, pageCount) => ({
        columns: [
          { text: `Generated by FleetIQ / ${meta.generatedAt}`, color: '#64748b', fontSize: 8 },
          { text: `Page ${currentPage} of ${pageCount}`, alignment: 'right', color: '#64748b', fontSize: 8 }
        ],
        margin: [28, 0]
      }),
      content: [
        this.pdfHeader(report, meta),
        { text: report.description, color: '#475569', fontSize: 9, margin: [0, 8, 0, 10] },
        this.pdfMeta(meta),
        { text: `Results / ${rows.length} rows`, style: 'sectionTitle', margin: [0, 14, 0, 6] },
        {
          table: { headerRows: 1, widths, body },
          layout: {
            fillColor: (rowIndex: number) => rowIndex === 0 ? '#0f172a' : rowIndex % 2 === 0 ? '#f8fafc' : null,
            hLineColor: () => '#e2e8f0',
            vLineColor: () => '#e2e8f0',
            paddingLeft: () => 5,
            paddingRight: () => 5,
            paddingTop: () => 4,
            paddingBottom: () => 4
          }
        }
      ],
      styles: {
        title: { fontSize: 18, bold: true, color: '#0f172a' },
        brand: { fontSize: 16, bold: true, color: '#0f766e' },
        sectionTitle: { fontSize: 11, bold: true, color: '#0f172a' },
        tableHeader: { bold: true, color: '#ffffff', fontSize: 7 },
        tableCell: { color: '#0f172a', fontSize: 7 }
      },
      defaultStyle: { font: 'Roboto' }
    };

    pdfMake.createPdf(doc).download(`${report.value}-${this.fmt(new Date())}.pdf`);
    this.exporting.set(false);
  }

  async exportDocx(): Promise<void> {
    const report = this.selectedReport();
    const rows = this.rows();
    if (!report || !rows.length) return;
    this.exporting.set(true);
    const cols = this.displayColumns();
    const meta = this.exportMeta(report);

    const table = new Table({
      width: { size: 100, type: WidthType.PERCENTAGE },
      rows: [
        new TableRow({
          tableHeader: true,
          children: cols.map(c => this.docxCell(c.title, true))
        }),
        ...rows.map(r => new TableRow({
          children: cols.map(c => this.docxCell(this.fmtCell(this.cellValue(r, c.dataIndex))))
        }))
      ]
    });

    const doc = new Document({
      sections: [{
        properties: { page: { size: { orientation: PageOrientation.LANDSCAPE } } },
        children: [
          new Paragraph({
            alignment: AlignmentType.RIGHT,
            children: [new TextRun({ text: 'FleetIQ', bold: true, size: 30, color: '0f766e' })]
          }),
          new Paragraph({ text: report.label, heading: HeadingLevel.TITLE }),
          new Paragraph({ text: report.description, spacing: { after: 180 } }),
          new Table({
            width: { size: 100, type: WidthType.PERCENTAGE },
            rows: [
              new TableRow({ children: [this.docxCell('Generated at', true), this.docxCell(meta.generatedAt), this.docxCell('Generated by', true), this.docxCell(meta.generatedBy)] }),
              new TableRow({ children: [this.docxCell('Date range', true), this.docxCell(meta.dateRange), this.docxCell('Vehicle', true), this.docxCell(meta.vehicle)] }),
              new TableRow({ children: [this.docxCell('Driver', true), this.docxCell(meta.driver), this.docxCell('Rows', true), this.docxCell(String(rows.length))] }),
            ]
          }),
          new Paragraph({ text: 'Results', heading: HeadingLevel.HEADING_2, spacing: { before: 220, after: 120 } }),
          table,
          new Paragraph({
            alignment: AlignmentType.CENTER,
            spacing: { before: 220 },
            children: [new TextRun({ text: 'Generated by FleetIQ reporting engine', color: '64748b', size: 18 })]
          })
        ]
      }]
    });

    const blob = await Packer.toBlob(doc);
    this.downloadBlob(blob, `${report.value}-${this.fmt(new Date())}.docx`);
    this.exporting.set(false);
  }

  fmtCell(v: unknown): string {
    if (v == null || v === '') return '-';
    if (typeof v === 'boolean') return v ? 'Yes' : 'No';
    if (typeof v === 'number') return Number.isInteger(v) ? v.toLocaleString('en-IN') : v.toLocaleString('en-IN', { maximumFractionDigits: 2 });
    if (typeof v === 'object') {
      const r = v as Record<string, unknown>;
      if ('name' in r) return String(r['name']);
      if ('first_name' in r || 'last_name' in r) return `${r['first_name'] ?? ''} ${r['last_name'] ?? ''}`.trim();
      return JSON.stringify(v);
    }
    return String(v);
  }

  cellValue(row: Record<string, unknown>, key: string): unknown {
    if (row[key] !== undefined && row[key] !== null) return row[key];
    const vehicle = row['vehicle'] as Record<string, unknown> | undefined;
    const driver = row['driver'] as Record<string, unknown> | undefined;
    const plan = row['plan'] as Record<string, unknown> | undefined;
    const user = row['user'] as Record<string, unknown> | undefined;
    const derived: Record<string, unknown> = {
      vehicle_name: vehicle?.['name'] || vehicle?.['registration_number'] || vehicle?.['plate_number'],
      vehicle_number: vehicle?.['registration_number'] || vehicle?.['plate_number'] || vehicle?.['name'],
      driver_name: driver ? `${driver['first_name'] ?? ''} ${driver['last_name'] ?? ''}`.trim() : undefined,
      plan_name: plan?.['name'],
      user_name: user ? `${user['first_name'] ?? ''} ${user['last_name'] ?? ''}`.trim() : undefined,
      user_email: user?.['email'],
    };
    return derived[key] ?? row[key] ?? '-';
  }

  historyText(report: ReportDef): string {
    const h = this.history()[report.value];
    if (!h) return 'Not yet generated';
    return `${new Date(h.generated_at).toLocaleString()} / ${h.row_count} rows`;
  }

  categoryColor(key: string): string {
    return this.categories.find(c => c.key === key)?.color ?? '#6366f1';
  }

  categoryCount(key: string): number {
    return this.reportDefs.filter(r => r.category === key).length;
  }

  private def(value: ReportType, label: string, description: string, icon: string, category: string, params: ParamType[], columns: [string, string][]): ReportDef {
    return { value, label, description, icon, category, params, columns: columns.map(([title, dataIndex]) => ({ title, dataIndex })) };
  }

  private extractRows(res: unknown): Record<string, unknown>[] {
    const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as unknown;
    if (Array.isArray(payload)) return payload as Record<string, unknown>[];
    const nested = this.findRows(payload);
    if (nested.length) return nested;
    return [];
  }

  private findRows(value: unknown, depth = 0): Record<string, unknown>[] {
    if (depth > 4 || value == null) return [];
    if (Array.isArray(value)) {
      return value.every(item => item && typeof item === 'object')
        ? value as Record<string, unknown>[]
        : [];
    }
    if (typeof value !== 'object') return [];
    const obj = value as Record<string, unknown>;
    for (const key of ['rows', 'items', 'data', 'results', 'vehicles', 'drivers', 'trips', 'payments', 'subscriptions']) {
      const found = this.findRows(obj[key], depth + 1);
      if (found.length) return found;
    }
    for (const child of Object.values(obj)) {
      const found = this.findRows(child, depth + 1);
      if (found.length) return found;
    }
    return [];
  }

  private exportMeta(report: ReportDef): ExportMeta {
    const f = this.generateForm.value;
    const vehicle = this.vehicles().find(v => v.id === f.vehicle_id);
    const driver = this.drivers().find(d => d.id === f.driver_id);
    const user = this.currentUser();
    return {
      report: report.label,
      generatedAt: new Date().toLocaleString(),
      generatedBy: user ? `${user.first_name} ${user.last_name}`.trim() || user.email : 'FleetIQ user',
      dateRange: `${f.date_from ? this.fmt(f.date_from) : 'All'} to ${f.date_to ? this.fmt(f.date_to) : 'All'}`,
      vehicle: vehicle ? `${vehicle.registration_number || vehicle.plate_number || vehicle.name} / ${vehicle.name}` : 'All vehicles',
      driver: driver ? `${driver.first_name} ${driver.last_name}` : 'All drivers',
      category: report.category,
      reportKey: report.value
    };
  }

  private pdfHeader(report: ReportDef, meta: ExportMeta): Content {
    return {
      columns: [
        {
          stack: [
            { text: report.label, style: 'title' },
            { text: `${meta.category} report / ${meta.reportKey}`, color: '#64748b', fontSize: 9, margin: [0, 3, 0, 0] }
          ]
        },
        {
          stack: [
            { text: 'FleetIQ', style: 'brand', alignment: 'right' },
            { text: 'Fleet Management System', color: '#64748b', fontSize: 8, alignment: 'right' }
          ],
          width: 160
        }
      ]
    };
  }

  private pdfMeta(meta: ExportMeta): Content {
    return {
      table: {
        widths: ['12%', '21%', '12%', '21%', '12%', '22%'],
        body: [
          [
            { text: 'Generated', style: 'tableHeader' },
            { text: meta.generatedAt, style: 'tableCell' },
            { text: 'User', style: 'tableHeader' },
            { text: meta.generatedBy, style: 'tableCell' },
            { text: 'Date range', style: 'tableHeader' },
            { text: meta.dateRange, style: 'tableCell' },
          ],
          [
            { text: 'Vehicle', style: 'tableHeader' },
            { text: meta.vehicle, style: 'tableCell' },
            { text: 'Driver', style: 'tableHeader' },
            { text: meta.driver, style: 'tableCell' },
            { text: 'Report key', style: 'tableHeader' },
            { text: meta.reportKey, style: 'tableCell' },
          ]
        ]
      },
      layout: {
        fillColor: (rowIndex: number, node: unknown, columnIndex: number) => columnIndex % 2 === 0 ? '#0f172a' : '#ffffff',
        hLineColor: () => '#cbd5e1',
        vLineColor: () => '#cbd5e1'
      }
    };
  }

  private docxCell(text: string, header = false): DocxTableCell {
    return new DocxTableCell({
      shading: header ? { fill: '0f172a' } : undefined,
      borders: {
        top: { style: BorderStyle.SINGLE, color: 'e2e8f0', size: 1 },
        bottom: { style: BorderStyle.SINGLE, color: 'e2e8f0', size: 1 },
        left: { style: BorderStyle.SINGLE, color: 'e2e8f0', size: 1 },
        right: { style: BorderStyle.SINGLE, color: 'e2e8f0', size: 1 },
      },
      children: [
        new Paragraph({
          children: [new TextRun({ text, bold: header, color: header ? 'ffffff' : '0f172a', size: header ? 18 : 17 })]
        })
      ]
    });
  }

  private downloadBlob(blob: Blob, filename: string): void {
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();
    URL.revokeObjectURL(url);
  }

  private titleize(key: string): string {
    return key.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
  }

  private csv(v: string): string {
    const escaped = v.replace(/"/g, '""');
    return /[",\n]/.test(escaped) ? `"${escaped}"` : escaped;
  }

  private fmt(d: Date | null): string {
    if (!d) return '';
    return d.toISOString().split('T')[0];
  }
}
