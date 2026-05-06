import {
  Component, ChangeDetectionStrategy, inject, signal, computed, OnInit
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { DragDropModule, CdkDragDrop } from '@angular/cdk/drag-drop';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { RbacService } from '../../services/rbac.service';
import { RbacModule, RbacSubmodule } from '../../models/rbac.model';
import { faIconClass } from '@core/utils/fa-icon.util';

export const ICON_OPTIONS = [
  { value: 'car',             label: 'Car' },
  { value: 'tool',            label: 'Tool' },
  { value: 'team',            label: 'Team' },
  { value: 'dollar',          label: 'Dollar' },
  { value: 'safety',          label: 'Safety' },
  { value: 'setting',         label: 'Setting' },
  { value: 'dashboard',       label: 'Dashboard' },
  { value: 'environment',     label: 'Map Pin' },
  { value: 'appstore',        label: 'App Grid' },
  { value: 'folder',          label: 'Folder' },
  { value: 'file-text',       label: 'Document' },
  { value: 'user',            label: 'User' },
  { value: 'key',             label: 'Key' },
  { value: 'mobile',          label: 'Mobile' },
  { value: 'shop',            label: 'Shop' },
  { value: 'thunderbolt',     label: 'Thunderbolt' },
  { value: 'alert',           label: 'Alert' },
  { value: 'pushpin',         label: 'Pin' },
  { value: 'credit-card',     label: 'Credit Card' },
  { value: 'trophy',          label: 'Trophy' },
  { value: 'swap',            label: 'Swap' },
  { value: 'bar-chart',       label: 'Bar Chart' },
  { value: 'robot',           label: 'Robot' },
  { value: 'bulb',            label: 'Bulb' },
  { value: 'line-chart',      label: 'Line Chart' },
  { value: 'branches',        label: 'Branches' },
  { value: 'customer-service',label: 'Support' },
];

@Component({
  selector: 'app-module-manager',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, DragDropModule,
    NzCardModule, NzButtonModule, NzIconModule, NzTagModule,
    NzBadgeModule, NzModalModule, NzFormModule, NzInputModule,
    NzSelectModule, NzSpaceModule, NzToolTipModule,
    NzEmptyModule, NzDividerModule,
  ],
  templateUrl: './module-manager.component.html',
  styleUrls: ['./module-manager.component.scss'],
})
export class ModuleManagerComponent implements OnInit {
  private readonly rbac    = inject(RbacService);
  private readonly message = inject(NzMessageService);
  private readonly modal   = inject(NzModalService);
  private readonly fb      = inject(FormBuilder);

  readonly modules  = computed(() => [...this.rbac.modules()].sort((a, b) => a.order - b.order));
  readonly iconOpts = ICON_OPTIONS;

  saving            = signal(false);
  moduleModalVisible = signal(false);
  subModalVisible    = signal(false);
  editingModule      = signal<RbacModule | null>(null);
  editingSub         = signal<RbacSubmodule | null>(null);
  activeModuleId     = signal<string | null>(null);

  moduleForm: FormGroup = this.fb.group({
    id:          ['', [Validators.required, Validators.pattern(/^mod-[a-z0-9]+(?:-[a-z0-9]+)*$/)]],
    name:        ['', [Validators.required, Validators.minLength(2)]],
    description: [''],
    icon:        ['setting', Validators.required],
  });

  subForm: FormGroup = this.fb.group({
    id:          ['', [Validators.required, Validators.pattern(/^sub-[a-z0-9]+(?:-[a-z0-9]+)*$/)]],
    module_id:   [{ value: '', disabled: true }, Validators.required],
    name:        ['', [Validators.required, Validators.minLength(2)]],
    description: [''],
    icon:        ['file-text', Validators.required],
  });

  ngOnInit(): void {
    this.rbac.getModules().subscribe();
  }

  // ── Drag-drop ──────────────────────────────────────────────────────────────

  dropModule(event: CdkDragDrop<RbacModule[]>): void {
    this.rbac.reorderModules(event.previousIndex, event.currentIndex);
  }

  dropSubmodule(event: CdkDragDrop<RbacSubmodule[]>, moduleId: string): void {
    this.rbac.reorderSubmodules(moduleId, event.previousIndex, event.currentIndex);
  }

  toggleExpand(moduleId: string): void {
    this.rbac.toggleModuleExpanded(moduleId);
  }

  // ── Module CRUD ────────────────────────────────────────────────────────────

  openCreateModule(): void {
    this.editingModule.set(null);
    this.moduleForm.get('id')?.enable();
    this.moduleForm.reset({ id: '', icon: 'setting' });
    this.moduleModalVisible.set(true);
  }

  openEditModule(mod: RbacModule, e: Event): void {
    e.stopPropagation();
    this.editingModule.set(mod);
    this.moduleForm.patchValue({ id: mod.id, name: mod.name, description: mod.description, icon: mod.icon });
    this.moduleForm.get('id')?.disable();
    this.moduleModalVisible.set(true);
  }

  saveModule(): void {
    if (this.moduleForm.invalid) { this.moduleForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.moduleForm.getRawValue();
    const editing = this.editingModule();
    const op = editing
      ? this.rbac.updateModule(editing.id, { name: val.name, description: val.description, icon: val.icon })
      : this.rbac.createModule(val);
    op.subscribe({
      next: () => {
        this.message.success(editing ? 'Module updated' : 'Module created');
        this.saving.set(false);
        this.moduleModalVisible.set(false);
      },
      error: (err) => { this.message.error(err?.message ?? 'Operation failed'); this.saving.set(false); },
    });
  }

  confirmDeleteModule(mod: RbacModule, e: Event): void {
    e.stopPropagation();
    this.modal.confirm({
      nzTitle: `Delete "${mod.name}"?`,
      nzContent: `This will permanently delete the module and all <strong>${mod.submodules.length} submodule(s)</strong>. Any roles using these submodules will lose their permissions.`,
      nzOkDanger: true,
      nzOkText: 'Delete',
      nzOnOk: () => new Promise(resolve => {
        this.rbac.deleteModule(mod.id).subscribe({
          next: () => { this.message.success('Module deleted'); resolve(true); },
          error: () => { this.message.error('Delete failed'); resolve(false); },
        });
      }),
    });
  }

  // ── Submodule CRUD ─────────────────────────────────────────────────────────

  openCreateSubmodule(moduleId: string, e: Event): void {
    e.stopPropagation();
    this.activeModuleId.set(moduleId);
    this.editingSub.set(null);
    this.subForm.get('id')?.enable();
    this.subForm.reset({ id: '', module_id: moduleId, icon: 'file-text' });
    this.subForm.get('module_id')?.disable();
    this.subModalVisible.set(true);
  }

  openEditSubmodule(sub: RbacSubmodule, e: Event): void {
    e.stopPropagation();
    this.activeModuleId.set(sub.module_id);
    this.editingSub.set(sub);
    this.subForm.patchValue({ id: sub.id, module_id: sub.module_id, name: sub.name, description: sub.description, icon: sub.icon });
    this.subForm.get('id')?.disable();
    this.subForm.get('module_id')?.disable();
    this.subModalVisible.set(true);
  }

  saveSubmodule(): void {
    if (this.subForm.invalid) { this.subForm.markAllAsTouched(); return; }
    const moduleId = this.activeModuleId()!;
    const editing  = this.editingSub();
    this.saving.set(true);
    const val = this.subForm.getRawValue();
    const op = editing
      ? this.rbac.updateSubmodule(moduleId, editing.id, { name: val.name, description: val.description, icon: val.icon })
      : this.rbac.createSubmodule(moduleId, val);
    op.subscribe({
      next: () => {
        this.message.success(editing ? 'Submodule updated' : 'Submodule added');
        this.saving.set(false);
        this.subModalVisible.set(false);
      },
      error: (err) => { this.message.error(err?.message ?? 'Operation failed'); this.saving.set(false); },
    });
  }

  confirmDeleteSubmodule(sub: RbacSubmodule, e: Event): void {
    e.stopPropagation();
    this.modal.confirm({
      nzTitle: `Delete submodule "${sub.name}"?`,
      nzContent: 'Any permissions assigned to this submodule across all roles will be removed.',
      nzOkDanger: true,
      nzOkText: 'Delete',
      nzOnOk: () => new Promise(resolve => {
        this.rbac.deleteSubmodule(sub.module_id, sub.id).subscribe({
          next: () => { this.message.success('Submodule deleted'); resolve(true); },
          error: () => { this.message.error('Delete failed'); resolve(false); },
        });
      }),
    });
  }

  get moduleModalTitle(): string { return this.editingModule() ? 'Edit Module' : 'New Module'; }
  get subModalTitle(): string    { return this.editingSub()    ? 'Edit Submodule' : 'New Submodule'; }

  faIcon(icon: string): string {
    return faIconClass(icon);
  }
}
