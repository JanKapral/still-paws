import 'package:material_ui/material_ui.dart';

import 'data/journal_repository.dart';
import 'screens/garden_screen.dart';
import 'theme/app_theme.dart';

class StillHereApp extends StatelessWidget {
  const StillHereApp({super.key, required this.repository});

  final JournalRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Still Here',
      theme: AppTheme.light,
      home: GardenScreen(repository: repository),
    );
  }
}
