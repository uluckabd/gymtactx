import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_recipient_service.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachLessonEditorPage extends StatefulWidget {
  const CoachLessonEditorPage({
    super.key,
    required this.gymId,
    required this.coachId,
    required this.type,
    required this.recipientService,
    this.lesson,
  });

  final String gymId;
  final String coachId;
  final CoachLessonType type;
  final CoachLessonRecipientService recipientService;
  final CoachLesson? lesson;

  @override
  State<CoachLessonEditorPage> createState() => _CoachLessonEditorPageState();
}

class _CoachLessonEditorPageState extends State<CoachLessonEditorPage> {
  static const _strings = AppStrings();
  static const double _padding = 16;
  static const double _spacing = 16;

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _capacityController = TextEditingController();

  final _usernameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  bool get _isIndividual => widget.type == CoachLessonType.individual;

  bool get _isEditing => widget.lesson != null;

  @override
  void initState() {
    super.initState();

    final lesson = widget.lesson;

    _nameController.text = lesson?.name ?? '';
    _descriptionController.text = lesson?.description ?? '';

    _durationController.text = (lesson?.durationMinutes ?? 45).toString();

    _capacityController.text = (lesson?.capacity ?? 10).toString();

    _usernameController.text = lesson?.recipient?.username ?? '';

    _firstNameController.text = lesson?.recipient?.firstName ?? '';

    _lastNameController.text = lesson?.recipient?.lastName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? _strings.coachEditLesson : _strings.coachAddLesson,
        ),
      ),

      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._buildLessonFields(),

                if (_isIndividual)
                  ..._buildStudentFields()
                else
                  _buildCapacityField(),

                const SizedBox(height: _spacing),

                _buildNotificationInformation(context),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: keyboardVisible ? null : _buildSaveButton(),
    );
  }

  // Ortak ders alanları

  List<Widget> _buildLessonFields() {
    return [
      _buildTextField(
        controller: _nameController,
        label: _strings.coachLessonName,
        icon: Icons.fitness_center_outlined,
        validator: _validateRequired,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _descriptionController,
        label: _strings.coachLessonDescription,
        icon: Icons.description_outlined,
        maxLines: 3,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _durationController,
        label: _strings.coachLessonDuration,
        icon: Icons.timer_outlined,
        keyboardType: TextInputType.number,
        validator: _validateDuration,
      ),

      const SizedBox(height: _spacing),
    ];
  }

  // Birebir ders öğrenci alanları

  List<Widget> _buildStudentFields() {
    return [
      Text(
        _strings.coachLessonStudent,
        style: Theme.of(context).textTheme.titleMedium,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _usernameController,
        label: _strings.coachStudentUsername,
        icon: Icons.alternate_email,
        validator: _validateRequired,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _firstNameController,
        label: _strings.coachStudentFirstName,
        icon: Icons.person_outline,
        validator: _validateRequired,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _lastNameController,
        label: _strings.coachStudentLastName,
        icon: Icons.person_outline,
        validator: _validateRequired,
      ),
    ];
  }

  // Grup dersi kapasitesi

  Widget _buildCapacityField() {
    return _buildTextField(
      controller: _capacityController,
      label: _strings.coachLessonParticipantCapacity,
      icon: Icons.groups_outlined,
      keyboardType: TextInputType.number,
      validator: _validateCapacity,
    );
  }

  // Ortak form bileşeni

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: maxLines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  // Bildirim bilgilendirme kartı

  Widget _buildNotificationInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            _isIndividual
                ? Icons.notifications_outlined
                : Icons.campaign_outlined,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              _isIndividual
                  ? _strings.coachIndividualNotificationInfo
                  : _strings.coachGroupNotificationInfo,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  // Kaydet butonu

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: _saveLesson,
            child: Text(
              _isEditing
                  ? _strings.coachSaveLesson
                  : _strings.coachCreateLesson,
            ),
          ),
        ),
      ),
    );
  }

  // Form doğrulamaları

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _strings.coachLessonRequiredField;
    }

    return null;
  }

  String? _validateDuration(String? value) {
    final duration = int.tryParse(value?.trim() ?? '');

    if (duration == null || duration <= 0) {
      return _strings.coachLessonInvalidDuration;
    }

    return null;
  }

  String? _validateCapacity(String? value) {
    final capacity = int.tryParse(value?.trim() ?? '');

    if (capacity == null || capacity < 2) {
      return _strings.coachLessonInvalidCapacity;
    }

    return null;
  }

  // Ders kaydetme

  void _saveLesson() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    CoachLessonRecipient? recipient;

    if (_isIndividual) {
      recipient = widget.recipientService.findRecipient(
        gymId: widget.gymId,
        username: _usernameController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
      );

      if (recipient == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_strings.coachStudentNotFound)));

        return;
      }
    }

    final lesson = CoachLesson(
      id:
          widget.lesson?.id ??
          'lesson_${DateTime.now().microsecondsSinceEpoch}',
      gymId: widget.gymId,
      coachId: widget.coachId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      type: widget.type,
      durationMinutes: int.parse(_durationController.text.trim()),
      capacity: _isIndividual ? 1 : int.parse(_capacityController.text.trim()),
      createdAt: widget.lesson?.createdAt ?? DateTime.now(),
      isActive: widget.lesson?.isActive ?? true,
      recipient: recipient,
    );

    if (!lesson.isValid) return;

    Navigator.of(context).pop(lesson);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _capacityController.dispose();

    _usernameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();

    super.dispose();
  }
}
