import { Injectable, signal, computed } from '@angular/core';

export type Theme = 'dark' | 'glass' | 'light';

export interface ChartColors {
  tooltipBg: string;
  tooltipBorder: string;
  tooltipText: string;
  axisColor: string;
  axisLabel: string;
  splitLine: string;
  pieBorder: string;
  labelPrimary: string;
  labelMuted: string;
}

const STORAGE_KEY = 'fleet_iq_theme';

const CHART_COLORS: Record<Theme, ChartColors> = {
  dark: {
    tooltipBg:     '#0F172A',
    tooltipBorder: '#334155',
    tooltipText:   '#E2E8F0',
    axisColor:     'rgba(148,163,184,0.15)',
    axisLabel:     '#475569',
    splitLine:     'rgba(148,163,184,0.06)',
    pieBorder:     '#1E293B',
    labelPrimary:  '#F1F5F9',
    labelMuted:    '#64748B',
  },
  glass: {
    tooltipBg:     'rgba(13,11,30,0.92)',
    tooltipBorder: 'rgba(255,255,255,0.14)',
    tooltipText:   '#F1F5F9',
    axisColor:     'rgba(255,255,255,0.10)',
    axisLabel:     'rgba(255,255,255,0.38)',
    splitLine:     'rgba(255,255,255,0.05)',
    pieBorder:     'rgba(13,11,30,0.5)',
    labelPrimary:  '#F1F5F9',
    labelMuted:    'rgba(255,255,255,0.4)',
  },
  light: {
    tooltipBg:     '#FFFFFF',
    tooltipBorder: '#E2E8F0',
    tooltipText:   '#0F172A',
    axisColor:     'rgba(0,0,0,0.10)',
    axisLabel:     '#94A3B8',
    splitLine:     'rgba(0,0,0,0.05)',
    pieBorder:     '#FFFFFF',
    labelPrimary:  '#0F172A',
    labelMuted:    '#64748B',
  },
};

@Injectable({ providedIn: 'root' })
export class ThemeService {
  readonly theme = signal<Theme>(this._load());

  readonly isDark = computed(() => this.theme() !== 'light');

  readonly chartColors = computed<ChartColors>(() => CHART_COLORS[this.theme()]);

  setTheme(t: Theme): void {
    this.theme.set(t);
    document.documentElement.setAttribute('data-theme', t);
    localStorage.setItem(STORAGE_KEY, t);
  }

  private _load(): Theme {
    const saved = localStorage.getItem(STORAGE_KEY) as Theme | null;
    const t: Theme = saved === 'dark' || saved === 'glass' || saved === 'light' ? saved : 'dark';
    document.documentElement.setAttribute('data-theme', t);
    return t;
  }
}
