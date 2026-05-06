import { Component, ChangeDetectionStrategy, signal, computed, inject, OnInit } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { CommonModule } from '@angular/common';
import { NzLayoutModule } from 'ng-zorro-antd/layout';
import { SidebarComponent } from '../sidebar/sidebar.component';
import { TopbarComponent } from '../topbar/topbar.component';
import { PageHeaderComponent } from '../page-header/page-header.component';
import { Store } from '@ngrx/store';
import { selectIsAdmin, selectCurrentUser } from '@core/store/auth/auth.selectors';

@Component({
  selector: 'app-shell',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, RouterOutlet, NzLayoutModule, SidebarComponent, TopbarComponent, PageHeaderComponent],
  template: `
    <nz-layout class="shell">
      <nz-sider
        class="shell__sider"
        nzCollapsible
        [nzCollapsed]="effectiveCollapsed()"
        [nzCollapsedWidth]="64"
        [nzWidth]="240"
        [nzTrigger]="null"
        nzTheme="dark"
        (mouseenter)="openSidebarPreview()"
        (mouseleave)="closeSidebarPreview()">
        <app-sidebar [collapsed]="effectiveCollapsed()" [isAdmin]="isAdmin()" />
      </nz-sider>

      <nz-layout class="shell__main" [class.collapsed]="collapsed()">
        <nz-header class="shell__header">
          <app-topbar
            [collapsed]="collapsed()"
            [user]="user()"
            (toggleSidebar)="toggleSidebar()" />
        </nz-header>
        <div class="shell__page-header">
          <app-page-header />
        </div>
        <nz-content class="shell__content">
          <router-outlet />
        </nz-content>
      </nz-layout>
    </nz-layout>
  `,
  styleUrls: ['./shell.component.scss']
})
export class ShellComponent implements OnInit {
  private readonly store = inject(Store);

  collapsed = signal(false);
  hoverExpanded = signal(false);
  effectiveCollapsed = computed(() => this.collapsed() && !this.hoverExpanded());
  isAdmin = this.store.selectSignal(selectIsAdmin);
  user = this.store.selectSignal(selectCurrentUser);

  ngOnInit(): void {
    const saved = localStorage.getItem('sidebar_collapsed');
    if (saved === 'true') this.collapsed.set(true);
  }

  openSidebarPreview(): void {
    if (this.collapsed()) {
      this.hoverExpanded.set(true);
    }
  }

  closeSidebarPreview(): void {
    this.hoverExpanded.set(false);
  }

  toggleSidebar(): void {
    this.hoverExpanded.set(false);
    this.collapsed.update(value => {
      const next = !value;
      localStorage.setItem('sidebar_collapsed', String(next));
      return next;
    });
  }
}
