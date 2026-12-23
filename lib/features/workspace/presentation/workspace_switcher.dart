import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

/// Daftar workspace milik profil aktif.
/// Dihitung ulang saat profil atau workspace aktif berubah
/// (termasuk setelah membuat workspace baru).
final profileWorkspacesProvider = FutureProvider<List<Workspace>>((ref) async {
  final profile = ref.watch(sessionProvider.select((s) => s.activeProfile));
  ref.watch(sessionProvider.select((s) => s.activeWorkspace?.id));

  if (profile == null) return const <Workspace>[];
  return ref.read(workspaceRepositoryProvider).forProfile(profile.id);
});

class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  static const _newKey = '__new__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionProvider).activeWorkspace;
    if (active == null) return const SizedBox.shrink();

    final workspaces =
        ref.watch(profileWorkspacesProvider).value ?? const <Workspace>[];

    return PopupMenuButton<String>(
      tooltip: 'Ganti workspace',
      onSelected: (id) {
        if (id == _newKey) {
          context.go(Routes.createWorkspace);
          return;
        }
        final ws = workspaces.where((w) => w.id == id).firstOrNull;
        if (ws != null && ws.id != active.id) {
          ref.read(authStateProvider.notifier).switchWorkspace(ws);
        }
      },
      itemBuilder: (_) => [
        for (final ws in workspaces)
          PopupMenuItem<String>(
            value: ws.id,
            child: Row(
              children: [
                Icon(ws.type == 'family'
                    ? Icons.family_restroom
                    : Icons.person),
                const SizedBox(width: 8),
                Flexible(child: Text(ws.name)),
                if (ws.id == active.id) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.check, size: 18),
                ],
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: _newKey,
          child: Row(
            children: [
              Icon(Icons.add),
              SizedBox(width: 8),
              Text('Tambah Workspace'),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active.type == 'family' ? Icons.family_restroom : Icons.person,
              size: 18,
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(active.name, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}