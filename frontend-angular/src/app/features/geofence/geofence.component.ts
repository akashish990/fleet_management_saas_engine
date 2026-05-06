import {
  Component, ChangeDetectionStrategy, inject, signal, OnInit, OnDestroy,
  AfterViewInit, ChangeDetectorRef
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import * as L from 'leaflet';
import { GeofenceService } from '@core/services/geofence.service';
import { Geofence, GeofenceCreate, GeofenceCoordinate, GeofenceType } from '@core/models/geofence.model';

@Component({
  selector: 'app-geofence',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzButtonModule, NzIconModule,
    NzTableModule, NzTagModule, NzModalModule, NzFormModule, NzInputModule,
    NzSelectModule, NzSwitchModule, NzPopconfirmModule, NzSpaceModule,
    NzToolTipModule, NzEmptyModule, NzDividerModule, NzInputNumberModule
  ],
  templateUrl: './geofence.component.html',
  styleUrls: ['./geofence.component.scss']
})
export class GeofenceComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly geofenceService = inject(GeofenceService);
  private readonly message = inject(NzMessageService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);

  geofences = signal<Geofence[]>([]);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editingGeofence = signal<Geofence | null>(null);
  drawing = signal(false);
  drawnCoords = signal<GeofenceCoordinate[]>([]);
  selectedGeofence = signal<Geofence | null>(null);

  private map: L.Map | null = null;
  private fenceLayer = new Map<number, L.Layer>();
  private drawingLayer: L.Polyline | null = null;
  private tempMarkers: L.Marker[] = [];

  readonly geofenceTypes: GeofenceType[] = ['polygon', 'circle'];

  form: FormGroup = this.fb.group({
    name:       ['', [Validators.required]],
    type:       ['polygon', [Validators.required]],
    radius:     [null],
    is_active:  [true],
  });

  get modalTitle(): string {
    return this.editingGeofence() ? 'Edit Geofence' : 'Create Geofence';
  }

  ngOnInit(): void {
    this.loadGeofences();
  }

  ngAfterViewInit(): void {
    this.initMap();
  }

  ngOnDestroy(): void {
    if (this.map) { this.map.remove(); this.map = null; }
  }

  private initMap(): void {
    this.map = L.map('geofence-map', {
      center: [20.5937, 78.9629],
      zoom: 5,
    });
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19
    }).addTo(this.map);

    this.map.on('click', (e: L.LeafletMouseEvent) => {
      if (!this.drawing()) return;
      const coord: GeofenceCoordinate = { lat: e.latlng.lat, lng: e.latlng.lng };
      this.drawnCoords.update(c => [...c, coord]);
      this.updateDrawingLayer();
      this.cdr.markForCheck();
    });
  }

  loadGeofences(): void {
    this.loading.set(true);
    this.geofenceService.list().subscribe({
      next: data => {
        this.geofences.set(data);
        this.loading.set(false);
        this.cdr.markForCheck();
        this.drawAllFences(data);
      },
      error: () => this.loading.set(false)
    });
  }

  private drawAllFences(fences: Geofence[]): void {
    if (!this.map) return;
    for (const [, layer] of this.fenceLayer) { (layer as L.Layer).remove(); }
    this.fenceLayer.clear();

    for (const f of fences) {
      if (!f.coordinates?.length) continue;
      const latlngs = f.coordinates.map(c => [c.lat, c.lng] as L.LatLngTuple);
      const polygon = L.polygon(latlngs, {
        color: '#4F46E5', fillColor: '#4F46E5', fillOpacity: 0.15, weight: 2
      }).bindPopup(`<b>${f.name}</b><br>Type: ${f.type}`).addTo(this.map);
      this.fenceLayer.set(f.id, polygon);
    }
  }

  selectGeofence(f: Geofence): void {
    this.selectedGeofence.set(f);
    const layer = this.fenceLayer.get(f.id);
    if (layer && this.map) {
      (layer as L.Polygon).openPopup();
      this.map.fitBounds((layer as L.Polygon).getBounds(), { padding: [40, 40] });
    }
  }

  openCreate(): void {
    this.editingGeofence.set(null);
    this.drawnCoords.set([]);
    this.form.reset({ name: '', type: 'polygon', radius: null, is_active: true });
    this.modalVisible.set(true);
  }

  openEdit(f: Geofence): void {
    this.editingGeofence.set(f);
    this.drawnCoords.set(f.coordinates || []);
    this.form.patchValue({ name: f.name, type: f.type, radius: f.radius, is_active: f.is_active });
    this.modalVisible.set(true);
  }

  startDrawing(): void {
    this.modalVisible.set(false);
    this.drawing.set(true);
    this.drawnCoords.set([]);
    this.clearDrawing();
    if (this.map) { this.map.getContainer().style.cursor = 'crosshair'; }
    this.message.info('Click on the map to draw the geofence boundary. Click "Finish" when done.');
  }

  finishDrawing(): void {
    this.drawing.set(false);
    if (this.map) { this.map.getContainer().style.cursor = ''; }
    this.modalVisible.set(true);
    this.message.success(`${this.drawnCoords().length} points drawn`);
  }

  cancelDrawing(): void {
    this.drawing.set(false);
    this.drawnCoords.set([]);
    this.clearDrawing();
    if (this.map) { this.map.getContainer().style.cursor = ''; }
    this.modalVisible.set(true);
  }

  private updateDrawingLayer(): void {
    if (!this.map) return;
    if (this.drawingLayer) { this.drawingLayer.remove(); }
    const coords = this.drawnCoords();
    if (coords.length < 2) return;
    const latlngs = coords.map(c => [c.lat, c.lng] as L.LatLngTuple);
    this.drawingLayer = L.polyline(latlngs, { color: '#4F46E5', dashArray: '6 4', weight: 2 }).addTo(this.map);
  }

  private clearDrawing(): void {
    if (this.drawingLayer) { this.drawingLayer.remove(); this.drawingLayer = null; }
    for (const m of this.tempMarkers) { m.remove(); }
    this.tempMarkers = [];
  }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.form.value;
    const body: GeofenceCreate = {
      name:        val.name,
      type:        val.type,
      coordinates: this.drawnCoords(),
      radius:      val.radius,
    };
    const editing = this.editingGeofence();
    const op = editing
      ? this.geofenceService.update(editing.id, body)
      : this.geofenceService.create(body);

    op.subscribe({
      next: () => {
        this.message.success(`Geofence ${editing ? 'updated' : 'created'}`);
        this.saving.set(false);
        this.modalVisible.set(false);
        this.clearDrawing();
        this.loadGeofences();
      },
      error: err => {
        this.message.error(err?.error?.message || 'Error saving geofence');
        this.saving.set(false);
      }
    });
  }

  delete(id: number): void {
    this.geofenceService.delete(id).subscribe({
      next: () => { this.message.success('Geofence deleted'); this.loadGeofences(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  closeModal(): void {
    this.modalVisible.set(false);
    this.clearDrawing();
  }
}
