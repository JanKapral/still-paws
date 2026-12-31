import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FlowerConfirmationScreen extends StatelessWidget {
  const FlowerConfirmationScreen({
    super.key,
    required this.petName,
    required this.onReadMemories,
  });

  final String petName;
  final VoidCallback onReadMemories;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('A flower for your pet')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.asset(
                          'assets/images/sleeping_pet.png',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Icon(
                      Icons.local_florist,
                      size: 52,
                      color: AppTheme.terracotta,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'A daisy for $petName',
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A small tribute, held quietly here.',
                      style: textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onReadMemories,
              child: const Text('Read memories'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Return to the garden'),
            ),
          ],
        ),
      ),
    );
  }
}
