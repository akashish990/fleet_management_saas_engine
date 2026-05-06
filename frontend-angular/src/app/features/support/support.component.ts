import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzListModule } from 'ng-zorro-antd/list';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { environment } from '@env/environment';
import { SupportTicket, TicketCreate, TicketReply } from '@core/models/support.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-support',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzTagModule, NzSpaceModule, NzListModule, NzDividerModule
  ],
  templateUrl: './support.component.html',
  styleUrls: ['./support.component.scss']
})
export class SupportComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/support`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  tickets = signal<SupportTicket[]>([]);
  selectedTicket = signal<SupportTicket | null>(null);
  loading = signal(true);
  saving = signal(false);
  createModalVisible = signal(false);
  detailModalVisible = signal(false);
  replyText = signal('');

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  form: FormGroup = this.fb.group({
    subject:     ['', [Validators.required]],
    description: ['', [Validators.required]],
    priority:    ['medium']
  });

  readonly priorities = ['low', 'medium', 'high', 'critical'];

  ngOnInit(): void { this.load(); }

  load(): void {
    this.loading.set(true);
    this.http.get<SupportTicket[]>(`${this.base}/tickets`).subscribe({
      next: r => { this.tickets.set(r); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.form.reset({ priority: 'medium' }); this.createModalVisible.set(true); }

  openDetail(ticket: SupportTicket): void {
    this.http.get<SupportTicket>(`${this.base}/tickets/${ticket.id}`).subscribe({
      next: r => { this.selectedTicket.set(r); this.detailModalVisible.set(true); }
    });
  }

  create(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    this.http.post<SupportTicket>(`${this.base}/tickets`, this.form.value).subscribe({
      next: () => { this.message.success('Ticket created'); this.saving.set(false); this.createModalVisible.set(false); this.load(); },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  sendReply(): void {
    const t = this.selectedTicket();
    if (!t || !this.replyText().trim()) return;
    this.http.post(`${this.base}/tickets/${t.id}/reply`, { message: this.replyText() }).subscribe({
      next: () => { this.message.success('Reply sent'); this.replyText.set(''); this.openDetail(t); },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }

  statusColor(s: string): string {
    return { open: 'blue', in_progress: 'gold', resolved: 'green', closed: 'default' }[s] || 'default';
  }

  priorityColor(p: string): string {
    return { critical: 'red', high: 'orange', medium: 'gold', low: 'blue' }[p] || 'default';
  }
}
