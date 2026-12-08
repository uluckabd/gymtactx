import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramLibraryCreateResult {
  const ProgramLibraryCreateResult({
    required this.name,
    required this.description,
    required this.durationWeeks,
  });

  final String name;
  final String description;
  final int durationWeeks;
}

class ProgramLibraryCreateDialog extends StatefulWidget {
  const ProgramLibraryCreateDialog({super.key, required this.isProgram});

  final bool isProgram;

  @override
  State<ProgramLibraryCreateDialog> createState() =>
      _ProgramLibraryCreateDialogState();
}

class _ProgramLibraryCreateDialogState
    extends State<ProgramLibraryCreateDialog> {
  static const _strings = AppStrings();

  final _formKey = GlobalKey<FormState>();

  String _name = '';
  String _description = '';
  int _durationWeeks = 4;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isProgram
            ? _strings.libraryCreateProgram
            : _strings.libraryCreateCategory,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildNameField(),

              if (widget.isProgram) ...[
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 16),
                _buildDurationField(),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_strings.libraryCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(_strings.libraryContinue)),
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      textInputAction: widget.isProgram
          ? TextInputAction.next
          : TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.isProgram
            ? _strings.libraryProgramName
            : _strings.libraryCategoryName,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return _strings.libraryNameRequired;
        }

        return null;
      },
      onSaved: (value) {
        _name = value?.trim() ?? '';
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: _strings.libraryProgramDescription,
      ),
      onSaved: (value) {
        _description = value?.trim() ?? '';
      },
    );
  }

  Widget _buildDurationField() {
    return TextFormField(
      initialValue: '4',
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(labelText: _strings.libraryProgramWeeks),
      validator: (value) {
        final weeks = int.tryParse(value?.trim() ?? '');

        if (weeks == null || weeks <= 0) {
          return _strings.libraryInvalidDuration;
        }

        return null;
      },
      onSaved: (value) {
        _durationWeeks = int.parse(value!.trim());
      },
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _formKey.currentState!.save();

    Navigator.of(context).pop(
      ProgramLibraryCreateResult(
        name: _name,
        description: _description,
        durationWeeks: _durationWeeks,
      ),
    );
  }
}
