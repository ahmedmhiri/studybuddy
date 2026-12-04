import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/validators/notes_validators.dart';

typedef SubjectSheetResult = ({String name, int colorValue});

/// Bottom sheet to create (name + color) or rename (name only) a subject.
Future<SubjectSheetResult?> showSubjectSheet(
  BuildContext context, {
  String? initialName,
}) {
  return showModalBottomSheet<SubjectSheetResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SubjectSheet(initialName: initialName),
  );
}

class _SubjectSheet extends StatefulWidget {
  const _SubjectSheet({this.initialName});

  final String? initialName;

  @override
  State<_SubjectSheet> createState() => _SubjectSheetState();
}

class _SubjectSheetState extends State<_SubjectSheet> {
  late final _name = TextEditingController(text: widget.initialName);
  int _selected = 0; // purely visual state
  String? _error;

  bool get _renaming => widget.initialName != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final error = NotesValidators.subjectName(_name.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop((
      name: _name.text.trim(),
      colorValue: AppColors.subjectPalette[_selected].toARGB32(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        24,
        16,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _renaming ? 'Rename subject' : 'New subject',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 40,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: 'Name', errorText: _error),
          ),
          if (!_renaming) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < AppColors.subjectPalette.length; i++)
                  Semantics(
                    label: 'Color ${i + 1}',
                    selected: i == _selected,
                    button: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _selected = i),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.subjectPalette[i],
                          child: i == _selected
                              ? const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColors.surface,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submit,
            child: Text(_renaming ? 'Rename' : 'Create'),
          ),
        ],
      ),
    );
  }
}
