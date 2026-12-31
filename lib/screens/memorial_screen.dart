import 'package:material_ui/material_ui.dart';

import '../data/journal_repository.dart';
import '../models/memorial.dart';
import '../theme/app_theme.dart';
import 'flower_confirmation_screen.dart';
import 'memorial_form_screen.dart';
import 'memory_book_screen.dart';

class MemorialScreen extends StatefulWidget {
  const MemorialScreen({
    super.key,
    required this.repository,
    required this.memorialId,
  });

  final JournalRepository repository;
  final int memorialId;

  @override
  State<MemorialScreen> createState() => _MemorialScreenState();
}

class _MemorialScreenState extends State<MemorialScreen> {
  late Future<Memorial?> _memorial;

  @override
  void initState() {
    super.initState();
    _loadMemorial();
  }

  void _loadMemorial() {
    _memorial = widget.repository.getMemorial(widget.memorialId);
  }

  Future<void> _edit(Memorial memorial) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MemorialFormScreen(
          repository: widget.repository,
          memorial: memorial,
        ),
      ),
    );
    if (mounted) {
      setState(_loadMemorial);
    }
  }

  Future<void> _delete(Memorial memorial) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${memorial.name}?'),
        content: const Text(
          'This memorial and its saved memories will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    await widget.repository.deleteMemorial(widget.memorialId);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('A place to remember'),
        actions: [
          FutureBuilder<Memorial?>(
            future: _memorial,
            builder: (context, snapshot) {
              final memorial = snapshot.data;
              if (memorial == null) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _edit(memorial);
                  if (value == 'delete') _delete(memorial);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit memorial')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete memorial'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<Memorial?>(
          future: _memorial,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final memorial = snapshot.data;
            if (memorial == null) {
              return const Center(child: Text('Memorial not found'));
            }
            return _MemorialDetails(
              repository: widget.repository,
              memorial: memorial,
              onEdit: () => _edit(memorial),
              onDelete: () => _delete(memorial),
            );
          },
        ),
      ),
    );
  }
}

class _MemorialDetails extends StatelessWidget {
  const _MemorialDetails({
    required this.repository,
    required this.memorial,
    required this.onEdit,
    required this.onDelete,
  });

  final JournalRepository repository;
  final Memorial memorial;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MemorialArtwork(name: memorial.name),
          const SizedBox(height: 24),
          Center(child: Text(memorial.name, style: textTheme.displaySmall)),
          if (memorial.speciesOrBreed?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                memorial.speciesOrBreed!.trim(),
                style: textTheme.bodyLarge,
              ),
            ),
          ],
          if (memorial.birthDate != null || memorial.deathDate != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${memorial.birthDate?.year ?? '—'} – ${memorial.deathDate?.year ?? '—'}',
                style: textTheme.bodyMedium,
              ),
            ),
            if (memorial.birthDate != null || memorial.deathDate != null)
              Center(
                child: Text(
                  [
                    if (memorial.birthDate != null)
                      'Born ${_formatDate(memorial.birthDate!)}',
                    if (memorial.deathDate != null)
                      'Remembered ${_formatDate(memorial.deathDate!)}',
                  ].join('  ·  '),
                  style: textTheme.bodyMedium,
                ),
              ),
          ],
          if (memorial.remembrance?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  memorial.remembrance!.trim(),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => FlowerConfirmationScreen(
                  petName: memorial.name,
                  onReadMemories: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => MemoryBookScreen(
                        repository: repository,
                        memorial: memorial,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.local_florist_outlined),
            label: const Text('Leave a flower'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => MemoryBookScreen(
                  repository: repository,
                  memorial: memorial,
                ),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Read memories'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit memorial'),
          ),
          TextButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete memorial'),
          ),
        ],
      ),
    );
  }
}

class _MemorialArtwork extends StatelessWidget {
  const _MemorialArtwork({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/memorial_scene.png',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  top: width * .50,
                  left: width * .24,
                  right: width * .24,
                  height: width * .12,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD6A5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontFamily: 'serif',
                        fontSize: 16,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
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
