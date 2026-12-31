class MemoryEntry {
  const MemoryEntry({
    this.id,
    required this.memorialId,
    required this.title,
    required this.occurredOn,
    required this.body,
  });

  final int? id;
  final int memorialId;
  final String title;
  final DateTime occurredOn;
  final String body;

  Map<String, Object?> toMap() => {
    'id': id,
    'memorial_id': memorialId,
    'title': title,
    'occurred_on': occurredOn.toIso8601String(),
    'body': body,
  };

  factory MemoryEntry.fromMap(Map<String, Object?> map) => MemoryEntry(
    id: map['id'] as int?,
    memorialId: map['memorial_id'] as int,
    title: map['title'] as String,
    occurredOn: DateTime.parse(map['occurred_on'] as String),
    body: map['body'] as String,
  );
}
