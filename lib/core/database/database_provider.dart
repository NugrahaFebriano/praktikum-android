import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provider singleton untuk AppDatabase.
/// Database harus hidup selama aplikasi aktif, jadi bukan autoDispose.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});