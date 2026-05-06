import {
  Component, ChangeDetectionStrategy, inject, signal, OnInit
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators, AbstractControl } from '@angular/forms';
import { Store } from '@ngrx/store';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzUploadModule, NzUploadFile } from 'ng-zorro-antd/upload';
import { NzAvatarModule } from 'ng-zorro-antd/avatar';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { AuthService } from '@core/services/auth.service';
import { UploadService } from '@core/services/upload.service';
import { HttpEventType } from '@angular/common/http';
import { filter, map } from 'rxjs/operators';
import { User, UserUpdate } from '@core/models/user.model';
import { selectCurrentUser } from '@core/store/auth/auth.selectors';
import * as AuthActions from '@core/store/auth/auth.actions';

function passwordMatchValidator(g: AbstractControl) {
  const pw = g.get('new_password')?.value;
  const confirm = g.get('confirm_password')?.value;
  return pw && confirm && pw !== confirm ? { mismatch: true } : null;
}

@Component({
  selector: 'app-profile',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzButtonModule, NzIconModule,
    NzFormModule, NzInputModule, NzUploadModule, NzAvatarModule, NzTagModule,
    NzDividerModule, NzAlertModule
  ],
  templateUrl: './profile.component.html',
  styleUrls: ['./profile.component.scss']
})
export class ProfileComponent implements OnInit {
  private readonly store = inject(Store);
  private readonly authService = inject(AuthService);
  private readonly uploadService = inject(UploadService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);

  currentUser = signal<User | null>(null);
  savingProfile = signal(false);
  savingPassword = signal(false);
  uploadingAvatar = signal(false);

  profileForm: FormGroup = this.fb.group({
    first_name: ['', [Validators.required]],
    last_name:  ['', [Validators.required]],
    phone:      [''],
    email:      [{ value: '', disabled: true }],
  });

  passwordForm: FormGroup = this.fb.group({
    current_password: ['', [Validators.required]],
    new_password:     ['', [Validators.required, Validators.minLength(8)]],
    confirm_password: ['', [Validators.required]],
  }, { validators: passwordMatchValidator });

  ngOnInit(): void {
    this.store.select(selectCurrentUser).subscribe(user => {
      if (user) {
        this.currentUser.set(user);
        this.profileForm.patchValue({
          first_name: user.first_name,
          last_name:  user.last_name,
          phone:      user.phone,
          email:      user.email,
        });
      }
    });
  }

  saveProfile(): void {
    if (this.profileForm.invalid) { this.profileForm.markAllAsTouched(); return; }
    this.savingProfile.set(true);
    const val: UserUpdate = {
      first_name: this.profileForm.value.first_name,
      last_name:  this.profileForm.value.last_name,
      phone:      this.profileForm.value.phone,
    };
    this.authService.updateProfile(val).subscribe({
      next: user => {
        this.currentUser.set(user);
        this.store.dispatch(AuthActions.updateUser({ user }));
        this.message.success('Profile updated successfully');
        this.savingProfile.set(false);
      },
      error: err => {
        this.message.error(err?.error?.message || 'Update failed');
        this.savingProfile.set(false);
      }
    });
  }

  changePassword(): void {
    if (this.passwordForm.invalid) { this.passwordForm.markAllAsTouched(); return; }
    this.savingPassword.set(true);
    this.authService.changePassword({
      current_password: this.passwordForm.value.current_password,
      new_password:     this.passwordForm.value.new_password,
    }).subscribe({
      next: () => {
        this.message.success('Password changed successfully');
        this.passwordForm.reset();
        this.savingPassword.set(false);
      },
      error: err => {
        this.message.error(err?.error?.message || 'Password change failed');
        this.savingPassword.set(false);
      }
    });
  }

  beforeAvatarUpload = (file: NzUploadFile): boolean => {
    const allowed = ['image/jpeg', 'image/png', 'image/webp'];
    if (!allowed.includes(file.type || '')) {
      this.message.error('Only JPG, PNG, or WebP images allowed');
      return false;
    }
    if ((file.size || 0) > 5 * 1024 * 1024) {
      this.message.error('Image must be smaller than 5MB');
      return false;
    }
    this.uploadAvatar(file as unknown as File);
    return false;
  };

  private uploadAvatar(file: File): void {
    this.uploadingAvatar.set(true);
    this.uploadService.upload('avatar', file).pipe(
      filter(event => event.type === HttpEventType.Response),
      map(event => (event as import('@angular/common/http').HttpResponse<import('@core/services/upload.service').UploadResponse>).body!)
    ).subscribe({
      next: res => {
        this.authService.updateProfile({ avatar_url: res.url }).subscribe({
          next: user => {
            this.currentUser.set(user);
            this.store.dispatch(AuthActions.updateUser({ user }));
            this.message.success('Avatar updated');
            this.uploadingAvatar.set(false);
          },
          error: () => { this.message.error('Failed to update avatar'); this.uploadingAvatar.set(false); }
        });
      },
      error: () => { this.message.error('Upload failed'); this.uploadingAvatar.set(false); }
    });
  }

  get userInitials(): string {
    const u = this.currentUser();
    if (!u) return '?';
    return `${u.first_name[0] || ''}${u.last_name[0] || ''}`.toUpperCase();
  }

  get passwordMismatch(): boolean {
    return this.passwordForm.hasError('mismatch') &&
      (this.passwordForm.get('confirm_password')?.touched ?? false);
  }
}
