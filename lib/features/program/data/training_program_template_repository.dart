import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/program/data/training_program_template_mock_data.dart';
import 'package:gymtactx/features/program/model/training_program_template.dart';

class TrainingProgramTemplateRepository extends ChangeNotifier {
  TrainingProgramTemplateRepository({
    Iterable<TrainingProgramTemplate>? initialTemplates,
  }) : _templates = List.unmodifiable(
         initialTemplates ?? TrainingProgramTemplateMockData.getTemplates(),
       );

  List<TrainingProgramTemplate> _templates;

  List<TrainingProgramTemplate> get templates => _templates;

  int get templateCount => _templates.length;

  bool addTemplate(TrainingProgramTemplate template) {
    if (!_isValid(template)) return false;

    if (_templates.any((item) => item.id == template.id)) {
      return false;
    }

    _templates = List.unmodifiable([..._templates, template]);

    notifyListeners();

    return true;
  }

  bool updateTemplate(TrainingProgramTemplate template) {
    if (!_isValid(template)) return false;

    final index = _templates.indexWhere((item) => item.id == template.id);

    if (index == -1) return false;

    final updatedTemplates = [..._templates];

    updatedTemplates[index] = template;

    _templates = List.unmodifiable(updatedTemplates);

    notifyListeners();

    return true;
  }

  bool removeTemplate(String id) {
    if (!_templates.any((item) => item.id == id)) {
      return false;
    }

    _templates = List.unmodifiable(_templates.where((item) => item.id != id));

    notifyListeners();

    return true;
  }

  TrainingProgramTemplate? getTemplate(String id) {
    for (final template in _templates) {
      if (template.id == id) {
        return template;
      }
    }

    return null;
  }

  bool _isValid(TrainingProgramTemplate template) {
    return template.id.trim().isNotEmpty &&
        template.name.trim().isNotEmpty &&
        template.program.durationWeeks > 0 &&
        template.program.totalExerciseCount > 0;
  }
}
