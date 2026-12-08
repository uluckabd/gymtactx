import 'package:gymtactx/features/program/model/training_program.dart';

class TrainingProgramTemplate {
  const TrainingProgramTemplate({
    required this.id,
    required this.program,
    required this.description,
    required this.iconKey,
  });

  final String id;
  final TrainingProgram program;
  final String description;
  final String iconKey;

  String get name => program.name;

  TrainingProgramTemplate copyWith({
    TrainingProgram? program,
    String? description,
    String? iconKey,
  }) {
    return TrainingProgramTemplate(
      id: id,
      program: program ?? this.program,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
    );
  }
}
