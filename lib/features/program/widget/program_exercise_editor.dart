import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramExerciseEditor extends StatefulWidget {
  const ProgramExerciseEditor({super.key, required this.exercise});

  final Exercise exercise;

  static Future<Exercise?> show(
    BuildContext context, {
    required Exercise exercise,
  }) {
    return showDialog<Exercise>(
      context: context,
      builder: (context) {
        return ProgramExerciseEditor(exercise: exercise);
      },
    );
  }

  @override
  State<ProgramExerciseEditor> createState() => _ProgramExerciseEditorState();
}

class _ProgramExerciseEditorState extends State<ProgramExerciseEditor> {
  static const _strings = AppStrings();

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _setController;
  late final TextEditingController _valueController;

  bool get _isTimed => widget.exercise.durationUnit != null;

  @override
  void initState() {
    super.initState();

    _setController = TextEditingController(
      text: '${widget.exercise.setCount ?? 1}',
    );

    _valueController = TextEditingController(
      text: _isTimed
          ? '${widget.exercise.duration ?? 1}'
          : '${widget.exercise.repetitionCount ?? 1}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.exercise.name),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNumberField(
              controller: _setController,
              label: _strings.programSetCount,
            ),

            const SizedBox(height: 16),

            _buildNumberField(
              controller: _valueController,
              label: _isTimed
                  ? widget.exercise.durationUnit!.title
                  : _strings.programRepetitionCount,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),

        FilledButton(
          onPressed: _save,
          child: Text(_strings.programSaveExercise),
        ),
      ],
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final number = int.tryParse(value ?? '');

        if (number == null || number <= 0) {
          return _strings.programInvalidExerciseValue;
        }

        return null;
      },
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final exercise = widget.exercise;

    final sets = int.parse(_setController.text);
    final value = int.parse(_valueController.text);

    final updatedExercise = Exercise(
      id: exercise.id,
      name: exercise.name,
      category: exercise.category,
      muscleGroup: exercise.muscleGroup,
      setCount: sets,
      repetitionCount: _isTimed ? null : value,
      duration: _isTimed ? value : null,
      durationUnit: exercise.durationUnit,
    );

    Navigator.of(context).pop(updatedExercise);
  }

  @override
  void dispose() {
    _setController.dispose();
    _valueController.dispose();

    super.dispose();
  }
}
