import '../../../core/database/app_database.dart';

/// Sealed class: state machine authentication.
/// `sealed` (Dart 3) membuat compiler memeriksa semua case pada `switch`.
sealed class AuthState {
  const AuthState();
}

/// Sedang bootstrap (baca storage dan DB).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Belum ada profil di device, masuk onboarding.
class AuthNeedsOnboarding extends AuthState {
  const AuthNeedsOnboarding();
}

/// Ada profil, tapi PIN belum diverifikasi.
class AuthNeedsPin extends AuthState {
  final AppProfile profile;
  const AuthNeedsPin(this.profile);
}

/// PIN sudah diverifikasi, tapi belum punya workspace aktif.
class AuthNeedsWorkspace extends AuthState {
  final AppProfile profile;
  const AuthNeedsWorkspace(this.profile);
}

/// Siap masuk aplikasi utama.
class AuthReady extends AuthState {
  final AppProfile profile;
  final Workspace workspace;
  const AuthReady(this.profile, this.workspace);
}