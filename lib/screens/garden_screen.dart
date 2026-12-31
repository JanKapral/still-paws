import 'package:material_ui/material_ui.dart';

import '../data/journal_repository.dart';
import '../models/memorial.dart';
import '../theme/app_theme.dart';
import '../widgets/memorial_card.dart';
import 'memorial_form_screen.dart';
import 'memorial_screen.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key, required this.repository});

  final JournalRepository repository;

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  late Future<List<Memorial>> _memorials;

  @override
  void initState() {
    super.initState();
    _loadMemorials();
  }

  void _loadMemorials() {
    _memorials = widget.repository.listMemorials();
  }

  Future<void> _openForm([Memorial? memorial]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MemorialFormScreen(
          repository: widget.repository,
          memorial: memorial,
        ),
      ),
    );
    if (mounted) {
      setState(_loadMemorials);
    }
  }

  Future<void> _openMemorial(Memorial memorial) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MemorialScreen(
          repository: widget.repository,
          memorialId: memorial.id!,
        ),
      ),
    );
    if (mounted) {
      setState(_loadMemorials);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Memorial>>(
          future: _memorials,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Unable to load your garden.',
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => setState(_loadMemorials),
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
            final memorials = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppTheme.forestGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.pets_outlined,
                          color: AppTheme.cream,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Still Here',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9E9DA),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'PRIVATE GARDEN',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.mutedGreen,
                            fontSize: 8,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'A LITTLE PLACE TO REMEMBER',
                    style: textTheme.labelSmall,
                  ),
                  const SizedBox(height: 10),
                  Text('The garden', style: textTheme.displaySmall),
                  const SizedBox(height: 6),
                  Text(
                    'A quiet place to visit the pets you miss.',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/garden_scene.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'YOUR MEMORIALS',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.mutedGreen,
                          ),
                        ),
                      ),
                      if (memorials.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _openForm(),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (memorials.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'A garden of your own',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your memories will have a quiet place to grow.',
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _openForm(),
                              child: const Text('Add a memorial'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...memorials.map(
                      (memorial) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MemorialCard(
                          memorial: memorial,
                          onTap: () => _openMemorial(memorial),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Divider(color: AppTheme.border),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      '✧  A little love lives on.',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
