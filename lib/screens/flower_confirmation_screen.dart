import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/memorial_artwork.dart';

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
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'A flower for $petName',
              style: textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            MemorialArtwork(name: petName),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_florist_outlined,
                  color: AppTheme.terracotta,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'A small flower for a life so loved.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Return to the garden'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onReadMemories,
              child: const Text('Read memories'),
            ),
          ],
        ),
      ),
    );
  }
}
