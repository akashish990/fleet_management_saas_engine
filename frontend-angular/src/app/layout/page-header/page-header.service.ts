import { Injectable, TemplateRef, signal } from '@angular/core';

@Injectable({ providedIn: 'root' })
export class PageHeaderService {
  readonly actions = signal<TemplateRef<unknown> | null>(null);
  private version = 0;

  setActions(template: TemplateRef<unknown> | null): void {
    const version = ++this.version;
    queueMicrotask(() => {
      if (version === this.version) {
        this.actions.set(template);
      }
    });
  }

  clearActions(template?: TemplateRef<unknown> | null): void {
    if (!template || this.actions() === template) {
      this.version++;
      this.actions.set(null);
    }
  }
}
