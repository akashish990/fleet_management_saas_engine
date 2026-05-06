import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpEvent } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';

export type UploadType = 'avatar' | 'document' | 'receipt';

export interface UploadResponse {
  url: string;
  filename?: string;
}

@Injectable({ providedIn: 'root' })
export class UploadService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/upload`;

  upload(type: UploadType, file: File): Observable<HttpEvent<UploadResponse>> {
    const formData = new FormData();
    formData.append('file', file);
    formData.append('type', type);
    return this.http.post<UploadResponse>(this.base, formData, {
      reportProgress: true,
      observe: 'events'
    });
  }
}
