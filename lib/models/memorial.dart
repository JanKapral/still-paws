class Memorial {
  const Memorial({
    this.id,
    required this.name,
    this.speciesOrBreed,
    this.birthDate,
    this.deathDate,
    this.remembrance,
  });

  final int? id;
  final String name;
  final String? speciesOrBreed;
  final DateTime? birthDate;
  final DateTime? deathDate;
  final String? remembrance;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'species_or_breed': speciesOrBreed,
    'birth_date': birthDate?.toIso8601String(),
    'death_date': deathDate?.toIso8601String(),
    'remembrance': remembrance,
  };

  factory Memorial.fromMap(Map<String, Object?> map) => Memorial(
    id: map['id'] as int?,
    name: map['name'] as String,
    speciesOrBreed: map['species_or_breed'] as String?,
    birthDate: map['birth_date'] == null
        ? null
        : DateTime.parse(map['birth_date'] as String),
    deathDate: map['death_date'] == null
        ? null
        : DateTime.parse(map['death_date'] as String),
    remembrance: map['remembrance'] as String?,
  );
}
