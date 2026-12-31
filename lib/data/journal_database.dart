import 'package:sqflite/sqflite.dart';

const journalDatabaseVersion = 2;

Future<void> configureJournalDatabase(Database database) async {
  await database.execute('PRAGMA foreign_keys = ON');
}

Future<void> createJournalSchema(Database database, int version) async {
  await database.execute('''
    CREATE TABLE memorials (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      species_or_breed TEXT,
      birth_date TEXT,
      death_date TEXT,
      remembrance TEXT
    )
  ''');
  await database.execute('''
    CREATE TABLE memories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      memorial_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      occurred_on TEXT NOT NULL,
      body TEXT NOT NULL,
      kind TEXT NOT NULL DEFAULT 'story',
      FOREIGN KEY (memorial_id) REFERENCES memorials (id) ON DELETE CASCADE
    )
  ''');
}

Future<void> upgradeJournalSchema(
  Database database,
  int oldVersion,
  int newVersion,
) async {
  if (oldVersion < 2 && newVersion >= 2) {
    await database.execute(
      "ALTER TABLE memories ADD COLUMN kind TEXT NOT NULL DEFAULT 'story'",
    );
  }
}
