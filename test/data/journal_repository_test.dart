import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:still_here/data/journal_repository.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/models/memory_entry.dart';

Future<File> _createUniqueDatabaseFile() async {
  final directory = Directory('${Directory.current.path}/test/data');
  for (var attempt = 0; attempt < 10; attempt++) {
    final candidate = File(
      '${directory.path}/journal_reopen_${pid}_${DateTime.now().microsecondsSinceEpoch}_$attempt.sqlite',
    );
    try {
      return await candidate.create(exclusive: true);
    } on FileSystemException {
      if (!await candidate.exists()) {
        rethrow;
      }
    }
  }
  throw StateError('Could not reserve a unique journal test database file.');
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('in-memory journal', () {
    late SqfliteJournalRepository repository;

    setUp(() async {
      repository = await SqfliteJournalRepository.open(
        databasePath: inMemoryDatabasePath,
      );
    });

    tearDown(() => repository.close());

    test('creates, lists, and retrieves memorials', () async {
      final memorial = Memorial(
        name: 'Juniper',
        speciesOrBreed: 'Cat',
        birthDate: DateTime(2012, 4, 3),
        deathDate: DateTime(2024, 8, 11),
        remembrance: 'Loved sunny windowsills.',
      );

      final id = await repository.saveMemorial(memorial);
      final saved = await repository.getMemorial(id);

      expect(saved, isNotNull);
      expect(saved!.id, id);
      expect(saved.name, memorial.name);
      expect(saved.speciesOrBreed, memorial.speciesOrBreed);
      expect(saved.birthDate, memorial.birthDate);
      expect(saved.deathDate, memorial.deathDate);
      expect(saved.remembrance, memorial.remembrance);
      expect(await repository.listMemorials(), hasLength(1));
    });

    test('updates an existing memorial', () async {
      final id = await repository.saveMemorial(Memorial(name: 'Juniper'));

      await repository.saveMemorial(
        Memorial(id: id, name: 'Juniper Rose', remembrance: 'Always nearby.'),
      );

      final saved = await repository.getMemorial(id);
      expect(saved?.name, 'Juniper Rose');
      expect(saved?.remembrance, 'Always nearby.');
      expect(await repository.listMemorials(), hasLength(1));
    });

    test('stores memories under their memorial and deletes an entry', () async {
      final juniperId = await repository.saveMemorial(
        Memorial(name: 'Juniper'),
      );
      final mossId = await repository.saveMemorial(Memorial(name: 'Moss'));
      final juniperMemory = MemoryEntry(
        memorialId: juniperId,
        title: 'The first day',
        occurredOn: DateTime(2020, 5, 6),
        body: 'You curled up in my coat.',
      );
      final juniperMemoryId = await repository.saveMemory(juniperMemory);
      final earlierJuniperMemoryId = await repository.saveMemory(
        MemoryEntry(
          memorialId: juniperId,
          title: 'The quiet morning',
          occurredOn: DateTime(2019, 3, 10),
          body: 'We watched the rain together.',
        ),
      );
      await repository.saveMemory(
        MemoryEntry(
          memorialId: mossId,
          title: 'A rainy walk',
          occurredOn: DateTime(2021, 2, 12),
          body: 'We splashed through every puddle.',
        ),
      );
      await repository.saveMemory(
        MemoryEntry(
          id: juniperMemoryId,
          memorialId: juniperId,
          title: 'The first day together',
          occurredOn: DateTime(2020, 5, 6),
          body: 'You curled up in my coat.',
        ),
      );

      final memories = await repository.listMemories(juniperId);
      expect(memories, hasLength(2));
      expect(memories.first.id, earlierJuniperMemoryId);
      expect(memories.first.title, 'The quiet morning');
      expect(memories.last.id, juniperMemoryId);
      expect(memories.last.memorialId, juniperId);
      expect(memories.last.title, 'The first day together');
      expect(memories.last.occurredOn, juniperMemory.occurredOn);
      expect(memories.last.body, juniperMemory.body);
      expect(await repository.listMemories(mossId), hasLength(1));

      await repository.deleteMemory(juniperMemoryId);
      expect(
        (await repository.listMemories(juniperId)).single.id,
        earlierJuniperMemoryId,
      );
      expect(await repository.listMemories(mossId), hasLength(1));
    });

    test('persists keepsake kinds for memories', () async {
      final memorialId = await repository.saveMemorial(
        Memorial(name: 'Juniper'),
      );
      const expectedKinds = ['story', 'letter', 'recipe', 'note'];

      for (final kind in expectedKinds) {
        await repository.saveMemory(
          MemoryEntry.fromMap({
            'memorial_id': memorialId,
            'title': 'A $kind',
            'occurred_on': '2024-06-01T00:00:00.000',
            'body': 'A keepsake.',
            'kind': kind,
          }),
        );
      }

      final memories = await repository.listMemories(memorialId);
      expect(
        memories.map((entry) => entry.toMap()['kind']).toList(),
        expectedKinds,
      );
    });

    test('unknown keepsake kinds fall back to story', () {
      final entry = MemoryEntry.fromMap({
        'memorial_id': 1,
        'title': 'A keepsake',
        'occurred_on': '2024-06-01T00:00:00.000',
        'body': 'A memory.',
        'kind': 'future-kind',
      });

      expect(entry.toMap()['kind'], 'story');
    });

    test('deletes a memorial and cascades to its memories', () async {
      final memorialId = await repository.saveMemorial(
        Memorial(name: 'Juniper'),
      );
      await repository.saveMemory(
        MemoryEntry(
          memorialId: memorialId,
          title: 'A favorite afternoon',
          occurredOn: DateTime(2022, 9, 15),
          body: 'We rested under the old tree.',
        ),
      );

      await repository.deleteMemorial(memorialId);

      expect(await repository.getMemorial(memorialId), isNull);
      expect(await repository.listMemorials(), isEmpty);
      expect(await repository.listMemories(memorialId), isEmpty);
    });
  });

  test('reads saved data after reopening a file-backed database', () async {
    final databaseFile = await _createUniqueDatabaseFile();
    final path = databaseFile.path;

    late SqfliteJournalRepository repository;
    var repositoryIsOpen = false;
    addTearDown(() async {
      if (repositoryIsOpen) {
        await repository.close();
      }
      if (await databaseFile.exists()) {
        await databaseFile.delete();
      }
    });

    repository = await SqfliteJournalRepository.open(databasePath: path);
    repositoryIsOpen = true;
    final memorialId = await repository.saveMemorial(
      Memorial(name: 'Juniper', remembrance: 'Loved the garden.'),
    );
    await repository.saveMemory(
      MemoryEntry(
        memorialId: memorialId,
        title: 'First spring',
        occurredOn: DateTime(2023, 4, 2),
        body: 'We watched the flowers open.',
      ),
    );
    await repository.close();
    repositoryIsOpen = false;

    repository = await SqfliteJournalRepository.open(databasePath: path);
    repositoryIsOpen = true;

    final memorial = await repository.getMemorial(memorialId);
    final memories = await repository.listMemories(memorialId);
    expect(memorial?.name, 'Juniper');
    expect(memorial?.remembrance, 'Loved the garden.');
    expect(memories, hasLength(1));
    expect(memories.single.title, 'First spring');
    expect(memories.single.body, 'We watched the flowers open.');
  });

  test('migrates version-one memories to the story keepsake kind', () async {
    final databaseFile = await _createUniqueDatabaseFile();
    addTearDown(() async {
      if (await databaseFile.exists()) {
        await databaseFile.delete();
      }
    });

    final legacyDatabase = await databaseFactory.openDatabase(
      databaseFile.path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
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
              FOREIGN KEY (memorial_id) REFERENCES memorials (id) ON DELETE CASCADE
            )
          ''');
          await database.insert('memorials', {'id': 7, 'name': 'Juniper'});
          await database.insert('memories', {
            'id': 11,
            'memorial_id': 7,
            'title': 'A quiet morning',
            'occurred_on': '2024-06-01T00:00:00.000',
            'body': 'We watched the rain.',
          });
        },
      ),
    );
    await legacyDatabase.close();

    final repository = await SqfliteJournalRepository.open(
      databasePath: databaseFile.path,
    );
    try {
      final entry = (await repository.listMemories(7)).single;
      expect(entry.title, 'A quiet morning');
      expect(entry.toMap()['kind'], 'story');
    } finally {
      await repository.close();
    }
  });
}
