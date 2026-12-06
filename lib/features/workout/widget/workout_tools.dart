import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';

import '../../../product/language/app_strings.dart';

class WorkoutTools extends StatefulWidget {
  const WorkoutTools({super.key, required this.controller});

  final WorkoutController controller;

  @override
  State<WorkoutTools> createState() => _WorkoutToolsState();
}

class _WorkoutToolsState extends State<WorkoutTools> {
  final _strings = const AppStrings();

  bool _isSheetOpen = false;

  WorkoutController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _WorkoutToolButton(
            title: _strings.workoutNote,
            icon: Icons.edit_note,
            onTap: () => _handleNote(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _WorkoutToolButton(
            title: _strings.restSettings,
            icon: Icons.timer_outlined,
            onTap: () => _handleRestSettings(context),
          ),
        ),
      ],
    );
  }

  Future<void> _handleNote(BuildContext context) async {
    if (_isSheetOpen || !mounted || !controller.session.isOngoing) {
      return;
    }

    final originalController = controller;

    _isSheetOpen = true;

    try {
      final note = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return _WorkoutNoteSheet(
            initialNote: originalController.session.note,
          );
        },
      );

      if (note == null ||
          !mounted ||
          !context.mounted ||
          !identical(originalController, controller) ||
          !controller.session.isOngoing) {
        return;
      }

      controller.updateNote(note);
    } finally {
      _isSheetOpen = false;
    }
  }

  Future<void> _handleRestSettings(BuildContext context) async {
    if (_isSheetOpen || !mounted || !controller.session.isOngoing) {
      return;
    }

    final originalController = controller;
    final exercise = controller.currentExercise;

    if (exercise == null) return;

    _isSheetOpen = true;

    try {
      final seconds = await showModalBottomSheet<int>(
        context: context,
        builder: (context) {
          return _RestSettingsSheet(initialSeconds: exercise.restSeconds);
        },
      );

      if (seconds == null ||
          !mounted ||
          !context.mounted ||
          !identical(originalController, controller) ||
          !identical(exercise, controller.currentExercise) ||
          !controller.session.isOngoing) {
        return;
      }

      controller.updateCurrentExerciseRestDuration(seconds);
    } finally {
      _isSheetOpen = false;
    }
  }
}

class _WorkoutToolButton extends StatelessWidget {
  const _WorkoutToolButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutNoteSheet extends StatefulWidget {
  const _WorkoutNoteSheet({required this.initialNote});

  final String initialNote;

  @override
  State<_WorkoutNoteSheet> createState() => _WorkoutNoteSheetState();
}

class _WorkoutNoteSheetState extends State<_WorkoutNoteSheet> {
  final _strings = const AppStrings();

  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();

    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          24,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _strings.workoutNote,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _noteController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(hintText: _strings.workoutNoteHint),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _handleSave,
                child: Text(_strings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSave() {
    Navigator.of(context).pop(_noteController.text.trim());
  }
}

class _RestSettingsSheet extends StatefulWidget {
  const _RestSettingsSheet({required this.initialSeconds});

  final int initialSeconds;

  @override
  State<_RestSettingsSheet> createState() => _RestSettingsSheetState();
}

class _RestSettingsSheetState extends State<_RestSettingsSheet> {
  final _strings = const AppStrings();

  late int _seconds;

  @override
  void initState() {
    super.initState();

    _seconds = widget.initialSeconds.clamp(0, 600).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _strings.restSettings,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              _strings.restTimeDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              _seconds == 0
                  ? _strings.restTimeDisabled
                  : _strings.secondsLabel(_seconds),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge,
            ),
            Slider(
              min: 0,
              max: 600,
              divisions: 40,
              value: _seconds.toDouble(),
              onChanged: _handleSlider,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _handleSave, child: Text(_strings.save)),
          ],
        ),
      ),
    );
  }

  void _handleSlider(double value) {
    final seconds = value.round();

    if (_seconds == seconds) return;

    setState(() {
      _seconds = seconds;
    });
  }

  void _handleSave() {
    Navigator.of(context).pop(_seconds);
  }
}
