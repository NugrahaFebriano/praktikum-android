import 'package:drift/drift.dart';

/// Profil lokal pada perangkat.
/// pin_hash & pin_salt nullable, jadi profil tanpa PIN diizinkan.
class AppProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withLength(min: 1, max: 64)();
  TextColumn get pinHash => text().nullable()();
  TextColumn get pinSalt => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}