import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

class StillHereApp extends StatelessWidget {
  const StillHereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Still Here',
      theme: AppTheme.light,
      home: const _EmptyGardenScreen(),
    );
  }
}

class _EmptyGardenScreen extends StatelessWidget {
  const _EmptyGardenScreen();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
                  Text('Still Here', style: textTheme.titleLarge),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              Text(
                'YOUR MEMORIALS',
                style: textTheme.labelSmall?.copyWith(
                  color: AppTheme.mutedGreen,
                ),
              ),
              const SizedBox(height: 10),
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
                        onPressed: () {},
                        child: const Text('Add a memorial'),
                      ),
                    ],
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
        ),
      ),
    );
  }
}
