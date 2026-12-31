import '../models/memory_entry.dart';

class MemoryPrompt {
  const MemoryPrompt({
    required this.id,
    required this.kind,
    required this.text,
  });

  final String id;
  final MemoryKind kind;
  final String text;

  String get label => switch (id) {
    'funny-habit' => 'Funny habits',
    'favorite-place' => 'Favorite places',
    'sound' => 'Sounds',
    'routine' => 'Routines',
    'first' => 'Firsts',
    'letter' => 'A letter',
    'recipe' => 'Recipes',
    'small-detail' => 'Little details',
    _ => text,
  };
}

const _prompts = <MemoryKind, List<MemoryPrompt>>{
  MemoryKind.story: [
    MemoryPrompt(
      id: 'funny-habit',
      kind: MemoryKind.story,
      text: 'What little habit made you smile?',
    ),
    MemoryPrompt(
      id: 'favorite-place',
      kind: MemoryKind.story,
      text: 'Where did your pet feel most at home?',
    ),
    MemoryPrompt(
      id: 'sound',
      kind: MemoryKind.story,
      text: 'What sound do you still remember?',
    ),
    MemoryPrompt(
      id: 'routine',
      kind: MemoryKind.story,
      text: 'What routine did you share?',
    ),
    MemoryPrompt(
      id: 'first',
      kind: MemoryKind.story,
      text: 'What was a memorable first together?',
    ),
  ],
  MemoryKind.letter: [
    MemoryPrompt(
      id: 'letter',
      kind: MemoryKind.letter,
      text: 'What would you like to tell them today?',
    ),
  ],
  MemoryKind.recipe: [
    MemoryPrompt(
      id: 'recipe',
      kind: MemoryKind.recipe,
      text: 'What treat or meal did you love sharing?',
    ),
  ],
  MemoryKind.note: [
    MemoryPrompt(
      id: 'small-detail',
      kind: MemoryKind.note,
      text: 'What small detail do you want to keep?',
    ),
  ],
};

List<MemoryPrompt> promptsFor(MemoryKind kind) => _prompts[kind] ?? const [];
