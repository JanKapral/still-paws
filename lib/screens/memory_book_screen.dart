import 'package:material_ui/material_ui.dart';

import '../data/journal_repository.dart';
import '../models/memorial.dart';
import '../models/memory_entry.dart';
import '../theme/app_theme.dart';
import 'memory_form_screen.dart';

class MemoryBookScreen extends StatefulWidget {
  const MemoryBookScreen({
    super.key,
    required this.repository,
    required this.memorial,
  });

  final JournalRepository repository;
  final Memorial memorial;

  @override
  State<MemoryBookScreen> createState() => _MemoryBookScreenState();
}

class _MemoryBookScreenState extends State<MemoryBookScreen> {
  late Future<List<MemoryEntry>> _memories;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  void _loadMemories() {
    _memories = widget.repository.listMemories(widget.memorial.id!);
  }

  Future<void> _openForm([MemoryEntry? entry]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MemoryFormScreen(
          repository: widget.repository,
          memorialId: widget.memorial.id!,
          entry: entry,
        ),
      ),
    );
    if (mounted) setState(_loadMemories);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: FutureBuilder<List<MemoryEntry>>(
          future: _memories,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Unable to load memories.',
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => setState(_loadMemories),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final memories = [...snapshot.data!]
              ..sort((a, b) => a.occurredOn.compareTo(b.occurredOn));
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Text(
                  "${widget.memorial.name.toUpperCase()}'S KEEPSAKES",
                  style: textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text('Memory book', style: textTheme.displaySmall),
                const SizedBox(height: 6),
                Text(
                  'The little things I never want to forget.',
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 7,
                    child: Image.asset(
                      'assets/images/sleeping_pet.png',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'FAVORITE MOMENTS',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppTheme.mutedGreen,
                        ),
                      ),
                    ),
                    Text(
                      memories.length.toString().padLeft(2, '0'),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.mutedGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (memories.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'No memories yet.',
                            style: textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Keep a favorite moment from life together.',
                            style: textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _openForm(),
                            child: const Text('Add a memory'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  ElevatedButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add a memory'),
                  ),
                  const SizedBox(height: 14),
                  ...memories.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _openForm(entry),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(entry.occurredOn),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppTheme.mutedGreen,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(entry.title, style: textTheme.titleLarge),
                                const SizedBox(height: 8),
                                Text(entry.body, style: textTheme.bodyLarge),
                                const SizedBox(height: 8),
                                Semantics(
                                  container: true,
                                  label:
                                      'Keepsake type: ${_kindLabel(entry.kind)}',
                                  excludeSemantics: true,
                                  child: Text(
                                    _kindLabel(entry.kind),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppTheme.mutedGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'The small things stay with us.',
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _kindLabel(MemoryKind kind) => switch (kind) {
    MemoryKind.story => 'Story',
    MemoryKind.letter => 'Letter',
    MemoryKind.recipe => 'Recipe',
    MemoryKind.note => 'Note',
  };
}
