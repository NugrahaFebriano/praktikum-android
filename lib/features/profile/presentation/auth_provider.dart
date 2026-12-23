import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage.dart';
import '../../workspace/data/workspace_repository.dart';
import '../data/profile_repository.dart';
import 'auth_state.dart';

/// State yang dipegang session (hanya hidup di memory).
class SessionState {
  final AppProfile? activeProfile;
  final Workspace? activeWorkspace;

  const SessionState({this.activeProfile, this.activeWorkspace});

  SessionState copyWith({
    AppProfile? activeProfile,
    Workspace? activeWorkspace,
    bool clearProfile = false,
    bool clearWorkspace = false,
  }) {
    return SessionState(
      activeProfile:
      clearProfile ? null : (activeProfile ?? this.activeProfile),
      activeWorkspace:
      clearWorkspace ? null : (activeWorkspace ?? this.activeWorkspace),
    );
  }
}

final sessionProvider =
NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  void setProfile(AppProfile? profile) {
    state = state.copyWith(
      activeProfile: profile,
      clearProfile: profile == null,
      clearWorkspace: true, // reset workspace saat ganti profil
    );
  }

  void setWorkspace(Workspace workspace) {
    state = state.copyWith(activeWorkspace: workspace);
  }

  void logout() {
    state = const SessionState();
  }
}

/// Auth state hasil hitungan dari session dan bootstrap.
/// Provider ini yang dibaca router untuk redirect.
final authStateProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    // Watch session: setiap session berubah, state dihitung ulang.
    final session = ref.watch(sessionProvider);

    // Kasus 1: session punya profil dan workspace -> siap.
    if (session.activeProfile != null && session.activeWorkspace != null) {
      return AuthReady(session.activeProfile!, session.activeWorkspace!);
    }

    // Kasus 2: session punya profil, belum workspace.
    if (session.activeProfile != null) {
      return AuthNeedsWorkspace(session.activeProfile!);
    }

    // Kasus 3: belum login. Cek storage dan DB.
    final storage = ref.read(secureStorageProvider);
    final profileRepo = ref.read(profileRepositoryProvider);

    final savedId = await storage.readActiveProfileId();
    if (savedId == null) return const AuthNeedsOnboarding();

    final profile = await profileRepo.findById(savedId);
    if (profile == null) {
      // Profil hilang (DB di-reset, storage belum): paksa onboarding ulang.
      await storage.clearActiveProfileId();
      return const AuthNeedsOnboarding();
    }

    return AuthNeedsPin(profile);
  }

  /// Dipanggil setelah PIN sukses diverifikasi.
  Future<void> unlockWithProfile(AppProfile profile) async {
    ref.read(sessionProvider.notifier).setProfile(profile);

    final wsRepo = ref.read(workspaceRepositoryProvider);
    final workspaces = await wsRepo.forProfile(profile.id);

    if (workspaces.isNotEmpty) {
      ref.read(sessionProvider.notifier).setWorkspace(workspaces.first);
    }
    // Kalau kosong, state otomatis menjadi AuthNeedsWorkspace.
  }

  /// Buat profil dan langsung login.
  Future<AppProfile> createProfileAndLogin({
    required String displayName,
    required String pin,
  }) async {
    final repo = ref.read(profileRepositoryProvider);
    final profile = await repo.createProfile(
      displayName: displayName,
      pin: pin,
    );

    // Simpan ID ke secure storage supaya dikenali saat app dibuka lagi.
    await ref.read(secureStorageProvider).saveActiveProfileId(profile.id);
    ref.read(sessionProvider.notifier).setProfile(profile);
    return profile;
  }

  /// Buat workspace dan jadikan aktif.
  Future<Workspace> createWorkspaceAndSelect({
    required String name,
    required String type,
  }) async {
    final profile = ref.read(sessionProvider).activeProfile;
    if (profile == null) throw StateError('Tidak ada profil aktif');

    final repo = ref.read(workspaceRepositoryProvider);
    final ws = await repo.createWorkspace(
      name: name,
      type: type,
      ownerProfileId: profile.id,
    );
    ref.read(sessionProvider.notifier).setWorkspace(ws);
    return ws;
  }

  /// Ganti workspace tanpa logout.
  Future<void> switchWorkspace(Workspace workspace) async {
    ref.read(sessionProvider.notifier).setWorkspace(workspace);
  }

  /// Kunci kembali: user harus memasukkan PIN lagi.
  /// Profil tetap ada di storage, jadi state menjadi AuthNeedsPin.
  void lock() {
    ref.read(sessionProvider.notifier).logout();
  }

  /// Logout penuh: hapus profil aktif dari storage.
  Future<void> logoutAndForget() async {
    ref.read(sessionProvider.notifier).logout();
    await ref.read(secureStorageProvider).clearActiveProfileId();
    ref.invalidateSelf();
  }
}