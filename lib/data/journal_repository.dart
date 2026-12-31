import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/memorial.dart';
import '../models/memory_entry.dart';
import 'journal_database.dart';

abstract interface class JournalRepository {
  Future<List<Memorial>> listMemorials();

  Future<Memorial?> getMemorial(int id);

  Future<int> saveMemorial(Memorial memorial);

  Future<void> deleteMemorial(int id);

  Future<List<MemoryEntry>> listMemories(int memorialId);

  Future<int> saveMemory(MemoryEntry entry);

  Future<void> deleteMemory(int id);
}

class SqfliteJournalRepository implements JournalRepository {
  SqfliteJournalRepository._(this._database);

  final Database _database;

  static Future<SqfliteJournalRepository> open({String? databasePath}) async {
    final path =
        databasePath ??
        join(await getDatabasesPath(), 'still_here_journal.sqlite');
    final database = await openDatabase(
      path,
      version: journalDatabaseVersion,
      onConfigure: configureJournalDatabase,
      onCreate: createJournalSchema,
      onUpgrade: upgradeJournalSchema,
    );
    return SqfliteJournalRepository._(database);
  }

  Future<void> close() => _database.close();

  @override
  Future<List<Memorial>> listMemorials() async {
    final rows = await _database.query('memorials', orderBy: 'id ASC');
    return rows.map(Memorial.fromMap).toList(growable: false);
  }

  @override
  Future<Memorial?> getMemorial(int id) async {
    final rows = await _database.query(
      'memorials',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Memorial.fromMap(rows.single);
  }

  @override
  Future<int> saveMemorial(Memorial memorial) async {
    final values = memorial.toMap()..remove('id');
    if (memorial.id == null) {
      return _database.insert('memorials', values);
    }

    final updated = await _database.update(
      'memorials',
      values,
      where: 'id = ?',
      whereArgs: [memorial.id],
    );
    if (updated > 0) {
      return memorial.id!;
    }

    return _database.insert('memorials', {'id': memorial.id, ...values});
  }

  @override
  Future<void> deleteMemorial(int id) async {
    await _database.delete('memorials', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<MemoryEntry>> listMemories(int memorialId) async {
    final rows = await _database.query(
      'memories',
      where: 'memorial_id = ?',
      whereArgs: [memorialId],
      orderBy: 'occurred_on ASC, id ASC',
    );
    return rows.map(MemoryEntry.fromMap).toList(growable: false);
  }

  @override
  Future<int> saveMemory(MemoryEntry entry) async {
    final values = entry.toMap()..remove('id');
    if (entry.id == null) {
      return _database.insert('memories', values);
    }

    final updated = await _database.update(
      'memories',
      values,
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    if (updated > 0) {
      return entry.id!;
    }

    return _database.insert('memories', {'id': entry.id, ...values});
  }

  @override
  Future<void> deleteMemory(int id) async {
    await _database.delete('memories', where: 'id = ?', whereArgs: [id]);
  }
}
