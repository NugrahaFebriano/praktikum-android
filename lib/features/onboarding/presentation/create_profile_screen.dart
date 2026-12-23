import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;

    // Nama dibawa lewat query parameter supaya layar PIN tidak butuh
    // provider tambahan. (Untuk produksi: pakai `extra` atau provider.)
    final encodedName = Uri.encodeComponent(_nameCtrl.text.trim());
    context.go('${Routes.pinSetup}?name=$encodedName');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.welcome),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Siapa yang akan menggunakan MoneyTrack?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Nama ini akan tampil di aplikasi.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                maxLength: 32,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  hintText: 'Contoh: Budi',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Nama wajib diisi';
                  if (t.length < 2) return 'Minimal 2 karakter';
                  return null;
                },
                onFieldSubmitted: (_) => _next(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _next,
                child: const Text('Lanjut'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}