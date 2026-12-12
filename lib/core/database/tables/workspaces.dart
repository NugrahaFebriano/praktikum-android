import 'package:drift/drift.dart';

/// Workspace: 'personal' atau 'family'. currency_code default IDR.
class Workspaces extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  TextColumn get ownerProfileId => text()();
  TextColumn get currencyCode =>
      text().withLength(min: 3, max: 3).withDefault(const Constant('IDR'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}