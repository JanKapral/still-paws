import 'package:material_ui/material_ui.dart';

import '../models/memorial.dart';
import '../theme/app_theme.dart';

class MemorialCard extends StatelessWidget {
  const MemorialCard({super.key, required this.memorial, required this.onTap});

  final Memorial memorial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = <String>[
      if (memorial.speciesOrBreed?.trim().isNotEmpty ?? false)
        memorial.speciesOrBreed!.trim(),
      if (memorial.birthDate != null || memorial.deathDate != null)
        _yearRange(memorial.birthDate, memorial.deathDate),
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9E9DA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: AppTheme.mutedGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memorial.name, style: textTheme.titleLarge),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(details.join('  ·  '), style: textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.mutedGreen),
            ],
          ),
        ),
      ),
    );
  }
}

String _yearRange(DateTime? birthDate, DateTime? deathDate) {
  if (birthDate != null && deathDate != null) {
    return '${birthDate.year} – ${deathDate.year}';
  }
  final date = birthDate ?? deathDate!;
  return '${date.year}';
}
