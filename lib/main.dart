import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/journal_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await SqfliteJournalRepository.open();
  runApp(StillHereApp(repository: repository));
}
