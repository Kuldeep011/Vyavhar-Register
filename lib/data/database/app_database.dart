import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

part 'app_database.g.dart';

@DataClassName('EventRow')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventType => text().withLength(min: 1, max: 32)();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  IntColumn get eventDate => integer()();
  TextColumn get place => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@DataClassName('EntryRow')
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get eventId =>
      integer().references(Events, #id, onDelete: KeyAction.cascade)();
  TextColumn get direction => text().withLength(min: 1, max: 16)();
  TextColumn get personName => text().withLength(min: 1, max: 120)();
  TextColumn get personNameNormalized => text().withLength(min: 1, max: 120)();
  TextColumn get village => text().nullable()();
  TextColumn get relation => text().withDefault(const Constant('other'))();
  TextColumn get giftType => text().withDefault(const Constant('cash'))();
  RealColumn get amount => real().withDefault(const Constant(0.0))();
  TextColumn get itemDescription => text().nullable()();
  IntColumn get entryDate => integer()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer()();
}

/// Normalizes a person's name for consistent indexing, grouping, and lookup.
String normalizeName(String raw) {
  return raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}

Future<String> getDatabaseFilePath() async {
  final dir = await getApplicationDocumentsDirectory();
  return p.join(dir.path, AppConstants.databaseFileName);
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = File(await getDatabaseFilePath());
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(tables: [Events, Entries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_entries_event_dir '
      'ON entries(event_id, direction, created_at DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_entries_person_norm '
      'ON entries(person_name_normalized);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_entries_village '
      'ON entries(village);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_events_date '
      'ON events(event_date DESC);',
    );
  }

  /// Runs SQLite integrity check; returns true if database is healthy.
  Future<bool> checkIntegrity() async {
    final res = await customSelect('PRAGMA quick_check;').get();
    if (res.isEmpty) return false;
    return res.first.data.values.first?.toString().toLowerCase() == 'ok';
  }
}
