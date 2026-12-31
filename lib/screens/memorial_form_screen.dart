import 'package:material_ui/material_ui.dart';

import '../data/journal_repository.dart';
import '../models/memorial.dart';

class MemorialFormScreen extends StatefulWidget {
  const MemorialFormScreen({
    super.key,
    required this.repository,
    this.memorial,
  });

  final JournalRepository repository;
  final Memorial? memorial;

  @override
  State<MemorialFormScreen> createState() => _MemorialFormScreenState();
}

class _MemorialFormScreenState extends State<MemorialFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _speciesController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _deathDateController;
  late final TextEditingController _remembranceController;
  String? _dateError;
  String? _saveError;
  bool _isSaving = false;

  bool get _isEditing => widget.memorial != null;

  @override
  void initState() {
    super.initState();
    final memorial = widget.memorial;
    _nameController = TextEditingController(text: memorial?.name ?? '');
    _speciesController = TextEditingController(
      text: memorial?.speciesOrBreed ?? '',
    );
    _birthDateController = TextEditingController(
      text: _dateInput(memorial?.birthDate),
    );
    _deathDateController = TextEditingController(
      text: _dateInput(memorial?.deathDate),
    );
    _remembranceController = TextEditingController(
      text: memorial?.remembrance ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _speciesController.dispose();
    _birthDateController.dispose();
    _deathDateController.dispose();
    _remembranceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _dateError = null);
    if (!_formKey.currentState!.validate()) return;

    final birthDate = _parseDate(_birthDateController.text);
    final deathDate = _parseDate(_deathDateController.text);
    if (birthDate != null &&
        deathDate != null &&
        birthDate.isAfter(deathDate)) {
      setState(
        () => _dateError = 'Birth date must be on or before the passing date.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    final memorial = widget.memorial;
    try {
      await widget.repository.saveMemorial(
        Memorial(
          id: memorial?.id,
          name: _nameController.text.trim(),
          speciesOrBreed: _optionalText(_speciesController.text),
          birthDate: birthDate,
          deathDate: deathDate,
          remembrance: _optionalText(_remembranceController.text),
        ),
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _saveError = 'Could not save your memorial. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit memorial' : 'Add a memorial'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                _isEditing
                    ? 'A few details about ${widget.memorial!.name}'
                    : 'A name to remember',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'This quiet garden is just for you.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('memorial-name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a name.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memorial-species-field'),
                controller: _speciesController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Species or breed (optional)',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memorial-birth-date-field'),
                controller: _birthDateController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Birth date (YYYY-MM-DD)',
                ),
                validator: _validateOptionalDate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memorial-death-date-field'),
                controller: _deathDateController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Passing date (YYYY-MM-DD)',
                ),
                validator: _validateOptionalDate,
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _dateError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memorial-remembrance-field'),
                controller: _remembranceController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'A little remembrance (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              if (_saveError != null) ...[
                Text(
                  _saveError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: Text(_isSaving ? 'Saving…' : 'Save memorial'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateOptionalDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (_parseDate(value) == null) return 'Enter a valid date (YYYY-MM-DD).';
    return null;
  }

  static DateTime? _parseDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;

    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static String _dateInput(DateTime? date) {
    if (date == null) return '';
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static String? _optionalText(String value) =>
      value.trim().isEmpty ? null : value.trim();
}
