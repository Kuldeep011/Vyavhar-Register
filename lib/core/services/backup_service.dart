import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../providers/app_providers.dart';

/// Storage Access Framework (SAF) based database backup & restore.
/// Requires zero broad storage permissions.
class BackupService {
  BackupService._();

  static const List<int> _sqliteHeader = [
    0x53, 0x51, 0x4C, 0x69, 0x74, 0x65, 0x20, 0x66,
    0x6F, 0x72, 0x6D, 0x61, 0x74, 0x20, 0x33, 0x00,
  ];

  /// Exports the SQLite DB file via Android SAF save dialog.
  /// Returns true if saved, false if cancelled.
  static Future<bool> exportBackup(WidgetRef ref) async {
    final db = ref.read(databaseProvider);
    // Flush WAL / checkpoint before copying.
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
    final dbPath = await getDatabaseFilePath();
    final dbFile = File(dbPath);
    if (!await dbFile.exists()) return false;

    final bytes = await dbFile.readAsBytes();
    final stamp = DateTime.now().toIso8601String().split('T').first;
    final outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Vyavhar Register Backup',
      fileName: 'vyavhar_backup_$stamp.db',
      bytes: bytes,
    );
    return outputPath != null;
  }

  /// Imports a SQLite backup file via Android SAF open dialog.
  /// Returns `null` if cancelled, `true` if restored, `false` if invalid file.
  static Future<bool?> importBackup(WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final picked = result.files.first;
    List<int>? bytes = picked.bytes;
    if (bytes == null && picked.path != null) {
      bytes = await File(picked.path!).readAsBytes();
    }
    if (bytes == null || !_isValidSqlite(bytes)) {
      return false;
    }

    final db = ref.read(databaseProvider);
    await db.close();

    final dbPath = await getDatabaseFilePath();
    final dbFile = File(dbPath);
    await dbFile.writeAsBytes(bytes, flush: true);

    // Clean up stale WAL/SHM files if present.
    for (final suffix in ['-wal', '-shm']) {
      final f = File('$dbPath$suffix');
      if (await f.exists()) {
        await f.delete();
      }
    }

    ref.invalidate(databaseProvider);
    ref.invalidate(eventsWithTotalsProvider);
    ref.invalidate(eventCountProvider);

    final newDb = ref.read(databaseProvider);
    return newDb.checkIntegrity();
  }

  static bool _isValidSqlite(List<int> bytes) {
    if (bytes.length < _sqliteHeader.length) return false;
    for (int i = 0; i < _sqliteHeader.length; i++) {
      if (bytes[i] != _sqliteHeader[i]) return false;
    }
    return true;
  }
}
