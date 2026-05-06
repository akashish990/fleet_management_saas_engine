import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle, VehicleGroup, VehicleGroupCreate } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-vehicle-groups',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzPopconfirmModule,
    NzSpaceModule, NzSelectModule
  ],
  templateUrl: './vehicle-groups.component.html',
  styleUrls: ['./vehicle-groups.component.scss']
})
export class VehicleGroupsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  groups = signal<VehicleGroup[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editing = signal<VehicleGroup | null>(null);

  form: FormGroup = this.fb.group({
    name:        ['', [Validators.required]],
    description: [''],
    vehicle_ids: [[]]
  });

  get modalTitle(): string { return this.editing() ? 'Edit Group' : 'Add Group'; }

  ngOnInit(): void {
    this.load();
    this.vehicleService.list({ page_size: 1000 }).subscribe({ next: res => this.vehicles.set(res.data) });
  }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  load(): void {
    this.loading.set(true);
    this.vehicleService.listGroups({ page_size: 20 }).subscribe({
      next: res => { this.groups.set(res.data); this.total.set(res.total); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.editing.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(g: VehicleGroup): void {
    this.editing.set(g);
    this.vehicleService.getGroup(g.id).subscribe({
      next: full => this.form.patchValue({
        name: full.name,
        description: full.description,
        vehicle_ids: (full.vehicles || []).map(v => v.id)
      }),
      error: () => this.form.patchValue({ ...g, vehicle_ids: [] })
    });
    this.modalVisible.set(true);
  }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.form.value as VehicleGroupCreate;
    const op = this.editing()
      ? this.vehicleService.updateGroup(this.editing()!.id, val)
      : this.vehicleService.createGroup(val);
    op.subscribe({
      next: () => { this.message.success('Saved'); this.saving.set(false); this.modalVisible.set(false); this.load(); },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  delete(id: number): void {
    this.vehicleService.deleteGroup(id).subscribe({
      next: () => { this.message.success('Deleted'); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }
}
