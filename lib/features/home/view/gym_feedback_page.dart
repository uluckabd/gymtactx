import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/gym_feedback_controller.dart';
import '../model/gym_feedback.dart';

class GymFeedbackPage extends StatefulWidget {
  const GymFeedbackPage({
    super.key,
    required this.gymId,
    required this.gymName,
    required this.memberId,
    required this.category,
  });

  final String gymId;
  final String gymName;
  final String memberId;

  final GymFeedbackCategory category;

  @override
  State<GymFeedbackPage> createState() => _GymFeedbackPageState();
}

class _GymFeedbackPageState extends State<GymFeedbackPage> {
  final AppStrings _strings = const AppStrings();

  final GymFeedbackController _feedbackController =
      GymFeedbackController.instance;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _descriptionController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.reportIssue)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _buildCategoryInformation(),
              const SizedBox(height: 24),
              _buildTitleField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
              const SizedBox(height: 20),
              _buildInformation(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  // Seçili kategori bilgisi

  Widget _buildCategoryInformation() {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _categoryIcon,
              size: 30,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.category.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.gymName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bildirim başlığı

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.next,
      maxLength: 80,
      decoration: InputDecoration(
        labelText: _strings.feedbackTitle,
        hintText: _strings.feedbackTitleHint,
        prefixIcon: const Icon(Icons.title_rounded),
      ),
      validator: _validateTitle,
    );
  }

  // Bildirim açıklaması

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      minLines: 5,
      maxLines: 8,
      maxLength: 500,
      decoration: InputDecoration(
        labelText: _strings.feedbackDescription,
        hintText: _strings.feedbackDescriptionHint,
        alignLabelWithHint: true,
      ),
      validator: _validateDescription,
    );
  }

  // Demo bilgisi

  Widget _buildInformation() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _strings.feedbackDemoNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Bildirim gönderme butonu

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _isSubmitting ? null : _submitFeedback,
        icon: const Icon(Icons.send_rounded),
        label: Text(_strings.sendFeedback),
      ),
    );
  }

  // Form doğrulamaları

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _strings.feedbackTitleRequired;
    }

    return null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _strings.feedbackDescriptionRequired;
    }

    return null;
  }

  // Bildirim oluşturma

  void _submitFeedback() {
    if (_isSubmitting) return;

    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    _feedbackController.createFeedback(
      gymId: widget.gymId,
      memberId: widget.memberId,
      title: _titleController.text,
      description: _descriptionController.text,
      category: widget.category,
    );

    Navigator.of(context).pop(true);
  }

  // Kategori ikonları

  IconData get _categoryIcon {
    switch (widget.category) {
      case GymFeedbackCategory.brokenEquipment:
        return Icons.build_outlined;

      case GymFeedbackCategory.cleaning:
        return Icons.cleaning_services_outlined;

      case GymFeedbackCategory.ventilation:
        return Icons.air_rounded;

      case GymFeedbackCategory.security:
        return Icons.security_rounded;

      case GymFeedbackCategory.equipmentRequest:
        return Icons.fitness_center_rounded;

      case GymFeedbackCategory.other:
        return Icons.chat_bubble_outline_rounded;
    }
  }
}
