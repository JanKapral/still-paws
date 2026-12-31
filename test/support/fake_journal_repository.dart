import 'package:still_here/data/journal_repository.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/models/memory_entry.dart';

class FakeJournalRepository implements JournalRepository {
  final List<Memorial> memorials = [];
  final List<MemoryEntry> memories = [];
  int _nextMemorialId = 1;
  int _nextMemoryId = 1;

  @override
  Future<void> deleteMemorial(int id) async {
    memorials.removeWhere((memorial) => memorial.id == id);
    memories.removeWhere((memory) => memory.memorialId == id);
  }

  @override
  Future<void> deleteMemory(int id) async {
    memories.removeWhere((memory) => memory.id == id);
  }

  @override
  Future<Memorial?> getMemorial(int id) async {
    for (final memorial in memorials) {
      if (memorial.id == id) return memorial;
    }
    return null;
  }

  @override
  Future<List<Memorial>> listMemorials() async => List.unmodifiable(memorials);

  @override
  Future<List<MemoryEntry>> listMemories(int memorialId) async => memories
      .where((memory) => memory.memorialId == memorialId)
      .toList(growable: false);

  @override
  Future<int> saveMemorial(Memorial memorial) async {
    final id = memorial.id ?? _nextMemorialId++;
    final saved = Memorial(
      id: id,
      name: memorial.name,
      speciesOrBreed: memorial.speciesOrBreed,
      birthDate: memorial.birthDate,
      deathDate: memorial.deathDate,
      remembrance: memorial.remembrance,
    );
    memorials.removeWhere((item) => item.id == id);
    memorials.add(saved);
    return id;
  }

  @override
  Future<int> saveMemory(MemoryEntry entry) async {
    final id = entry.id ?? _nextMemoryId++;
    memories.removeWhere((item) => item.id == id);
    memories.add(
      MemoryEntry(
        id: id,
        memorialId: entry.memorialId,
        title: entry.title,
        occurredOn: entry.occurredOn,
        body: entry.body,
        kind: entry.kind,
      ),
    );
    return id;
  }
}
