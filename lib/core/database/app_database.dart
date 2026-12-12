import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';

// File ini dibuat otomatis oleh build_runner (belum ada sampai langkah 4 di bawah)
part 'app_database.g.dart';

/// Database utama MoneyTrack.
@DriftDatabase(tables: [AppProfiles, Workspaces])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Konstruktor untuk testing dengan database in-memory.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Belum ada migrasi, masih versi 1
    },
    beforeOpen: (details) async {
      // Foreign key SQLite default OFF, wajib dinyalakan tiap koneksi
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'moneytrack.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}