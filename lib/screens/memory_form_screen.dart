import 'package:material_ui/material_ui.dart';

import '../data/journal_repository.dart';
import '../data/memory_prompts.dart';
import '../models/memory_entry.dart';

class MemoryFormScreen extends StatefulWidget {
  const MemoryFormScreen({
    super.key,
    required this.repository,
    required this.memorialId,
    this.entry,
  });

  final JournalRepository repository;
  final int memorialId;
  final MemoryEntry? entry;

  @override
  State<MemoryFormScreen> createState() => _MemoryFormScreenState();
}

class _MemoryFormScreenState extends State<MemoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _bodyController;
  bool _isSaving = false;
  String? _saveError;
  late MemoryKind _kind;
  MemoryPrompt? _selectedPrompt;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _dateController = TextEditingController(
      text: _dateInput(widget.entry?.occurredOn ?? DateTime.now()),
    );
    _bodyController = TextEditingController(text: widget.entry?.body ?? '');
    _kind = widget.entry?.kind ?? MemoryKind.story;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final occurredOn = _parseDate(_dateController.text);
    if (occurredOn == null) {
      setState(() => _saveError = 'Enter a valid date (YYYY-MM-DD).');
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await widget.repository.saveMemory(
        MemoryEntry(
          id: widget.entry?.id,
          memorialId: widget.memorialId,
          title: _titleController.text.trim(),
          occurredOn: occurredOn,
          body: _bodyController.text.trim(),
          kind: _kind,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(
          () => _saveError = 'Could not save your memory. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final entry = widget.entry;
    if (entry == null) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this memory?'),
        content: const Text(
          'This keepsake will be removed from the memory book.',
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
    try {
      await widget.repository.deleteMemory(entry.id!);
    } catch (_) {
      if (mounted) {
        setState(
          () => _saveError = 'Could not delete your memory. Please try again.',
        );
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit memory' : 'Add a memory')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                _isEditing
                    ? 'A keepsake to remember'
                    : 'A moment worth keeping',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'A few details from a life together.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('memory-title-field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a title.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memory-date-field'),
                controller: _dateController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Date (YYYY-MM-DD)',
                ),
              ),
              const SizedBox(height: 16),
              Text('Keepsake type', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: MemoryKind.values.map((kind) {
                  return ChoiceChip(
                    key: Key('memory-kind-${kind.name}'),
                    label: Text(_kindLabel(kind)),
                    selected: _kind == kind,
                    onSelected: (selected) {
                      if (!selected) return;
                      setState(() {
                        _kind = kind;
                        _selectedPrompt = null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('A prompt, if it helps', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: promptsFor(_kind).map((prompt) {
                  return ActionChip(
                    key: Key('memory-prompt-${prompt.id}'),
                    label: Text(prompt.label),
                    onPressed: () => setState(() {
                      _selectedPrompt = prompt;
                    }),
                  );
                }).toList(),
              ),
              if (_selectedPrompt != null) ...[
                const SizedBox(height: 8),
                Card(
                  key: const Key('memory-prompt-inspiration'),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(_selectedPrompt!.text),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('memory-body-field'),
                controller: _bodyController,
                minLines: 5,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Memory',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a memory.'
                    : null,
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
                child: Text(_isSaving ? 'Saving…' : 'Save memory'),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _delete,
                  child: const Text('Delete memory'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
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

  static String _dateInput(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _kindLabel(MemoryKind kind) => switch (kind) {
    MemoryKind.story => 'Story',
    MemoryKind.letter => 'Letter',
    MemoryKind.recipe => 'Recipe',
    MemoryKind.note => 'Note',
  };
}
