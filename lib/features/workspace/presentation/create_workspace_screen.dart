import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../profile/presentation/auth_provider.dart';

class CreateWorkspaceScreen extends ConsumerStatefulWidget {
  const CreateWorkspaceScreen({super.key});

  @override
  ConsumerState<CreateWorkspaceScreen> createState() =>
      _CreateWorkspaceScreenState();
}

class _CreateWorkspaceScreenState extends ConsumerState<CreateWorkspaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _type = 'personal';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref
          .read(authStateProvider.notifier)
          .createWorkspaceAndSelect(name: _nameCtrl.text, type: _type);
      // Router otomatis redirect ke /home.
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;
    // Sudah punya workspace = sedang menambah workspace baru, boleh batal.
    final canCancel = session.activeWorkspace != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Workspace'),
        automaticallyImplyLeading: false,
        leading: canCancel
            ? IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go(Routes.home),
        )
            : null,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (profile != null)
                Text(
                  'Hai, ${profile.displayName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              const SizedBox(height: 8),
              Text(
                canCancel
                    ? 'Tambah workspace baru untuk memisahkan data keuangan.'
                    : 'Buat workspace pertama Anda. '
                    'Workspace memisahkan data keuangan.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 32,
                decoration: const InputDecoration(
                  labelText: 'Nama workspace',
                  hintText: 'Contoh: Keuangan Rumah',
                  prefixIcon: Icon(Icons.folder_outlined),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Nama wajib diisi';
                  if (t.length < 2) return 'Minimal 2 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Tipe workspace',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'personal',
                    label: Text('Pribadi'),
                    icon: Icon(Icons.person_outline),
                  ),
                  ButtonSegment(
                    value: 'family',
                    label: Text('Keluarga'),
                    icon: Icon(Icons.family_restroom),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('Buat Workspace'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}