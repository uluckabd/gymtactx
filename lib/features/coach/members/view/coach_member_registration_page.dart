import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/members/controller/member_registration_controller.dart';
import 'package:gymtactx/features/coach/members/widget/registration/member_link_code_card.dart';
import 'package:gymtactx/features/coach/members/widget/registration/member_membership_step.dart';
import 'package:gymtactx/features/coach/members/widget/registration/member_personal_information_step.dart';
import 'package:gymtactx/features/members/model/member_registration_result.dart';
import 'package:gymtactx/features/program/widget/training_program_builder.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_step_indicator.dart';

class CoachMemberRegistrationPage extends StatefulWidget {
  const CoachMemberRegistrationPage({
    super.key,
    required this.gymId,
    required this.coachId,
    required this.trainerName,
  });

  final String gymId;
  final String coachId;
  final String trainerName;

  @override
  State<CoachMemberRegistrationPage> createState() =>
      _CoachMemberRegistrationPageState();
}

class _CoachMemberRegistrationPageState
    extends State<CoachMemberRegistrationPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 24;

  final _controller = MemberRegistrationController();

  bool _isSaving = false;
  bool _isClosing = false;

  @override
  Widget build(BuildContext context) {
    return PopScope<MemberRegistrationResult>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(_strings.memberRegistrationTitle),
          actions: [
            IconButton(
              onPressed: _confirmCancel,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildStepIndicator(),

              const Divider(),

              Expanded(child: _buildStepContent()),

              if (MediaQuery.viewInsetsOf(context).bottom == 0)
                _buildNavigationButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // Kayıt aşamaları göstergesi

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.all(_padding),
      child: ValueListenableBuilder<int>(
        valueListenable: _controller.currentStep,
        builder: (context, step, child) {
          return AppStepIndicator(
            currentStep: step,
            steps: [
              _strings.memberRegistrationPersonalStep,
              _strings.memberRegistrationMembershipStep,
              _strings.memberRegistrationProgramStep,
            ],
          );
        },
      ),
    );
  }

  // Aktif kayıt aşaması

  Widget _buildStepContent() {
    return ValueListenableBuilder<int>(
      valueListenable: _controller.currentStep,
      builder: (context, step, child) {
        return SingleChildScrollView(
          key: ValueKey(step),
          padding: const EdgeInsets.all(_padding),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: _getStepContent(step),
        );
      },
    );
  }

  Widget _getStepContent(int step) {
    switch (step) {
      case 0:
        return MemberPersonalInformationStep(controller: _controller);

      case 1:
        return MemberMembershipStep(controller: _controller);

      case 2:
        return _buildProgramStep();

      default:
        return const SizedBox.shrink();
    }
  }

  // Program hazırlama aşaması

  Widget _buildProgramStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.memberTrainingProgram,
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 8),

        Text(
          _strings.memberRegistrationProgramOptional,
          style: Theme.of(context).textTheme.bodySmall,
        ),

        const SizedBox(height: _spacing),

        _buildProgramDuration(),

        const SizedBox(height: _spacing),

        TrainingProgramBuilder(controller: _controller.programBuilder),

        const SizedBox(height: _spacing),

        _buildRegistrationSummary(),

        const SizedBox(height: _spacing),

        ValueListenableBuilder<String>(
          valueListenable: _controller.linkCode,
          builder: (context, code, child) {
            return MemberLinkCodeCard(
              code: code,
              onRegenerate: _controller.regenerateLinkCode,
            );
          },
        ),
      ],
    );
  }

  // Program süresi

  Widget _buildProgramDuration() {
    return ValueListenableBuilder<int>(
      valueListenable: _controller.programDurationWeeks,
      builder: (context, weeks, child) {
        return DropdownButtonFormField<int>(
          value: weeks,
          decoration: InputDecoration(
            labelText: _strings.memberProgramDuration,
            prefixIcon: const Icon(Icons.calendar_month),
          ),
          items: [
            for (final value in [4, 8, 12])
              DropdownMenuItem(
                value: value,
                child: Text(_strings.memberProgramWeeks(value)),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              _controller.changeProgramDuration(value);
            }
          },
        );
      },
    );
  }

  // Kayıt özeti

  Widget _buildRegistrationSummary() {
    return ListenableBuilder(
      listenable: _controller.programBuilder.trainingDays,
      builder: (context, child) {
        final theme = Theme.of(context);
        final localizations = MaterialLocalizations.of(context);

        final activeDays = _controller.programBuilder.trainingDays.value
            .where((day) => !day.isEmpty)
            .length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _strings.memberRegistrationSummary,
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 16),

                Text(_controller.fullName, style: theme.textTheme.titleLarge),

                const Divider(),

                _buildSummaryRow(
                  _strings.memberMembershipDuration,
                  _strings.memberDurationMonths(
                    _controller.membershipMonths.value,
                  ),
                ),

                _buildSummaryRow(
                  _strings.memberMembershipStart,
                  localizations.formatShortDate(
                    _controller.membershipStartDate.value,
                  ),
                ),

                _buildSummaryRow(
                  _strings.memberMembershipEnd,
                  localizations.formatShortDate(_controller.membershipEndDate),
                ),

                _buildSummaryRow(_strings.programTrainingDays, '$activeDays'),

                _buildSummaryRow(
                  _strings.programSelectedExercises,
                  '${_controller.programBuilder.totalExerciseCount}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(title)),

          const SizedBox(width: 8),

          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }

  // Geri, devam et ve kaydet butonları

  Widget _buildNavigationButtons() {
    return ValueListenableBuilder<int>(
      valueListenable: _controller.currentStep,
      builder: (context, step, child) {
        final isFirst = step == 0;
        final isLast = step == MemberRegistrationController.totalSteps - 1;

        return Padding(
          padding: const EdgeInsets.all(_padding),
          child: Row(
            children: [
              if (!isFirst) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _handleBack,
                    child: Text(_strings.memberRegistrationBack),
                  ),
                ),

                const SizedBox(width: 12),
              ],

              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: isLast ? _saveRegistration : _nextStep,
                  icon: Icon(
                    isLast ? Icons.check_circle_outline : Icons.arrow_forward,
                  ),
                  label: Text(
                    isLast
                        ? _strings.memberSaveRegistration
                        : _strings.memberRegistrationContinue,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();
    _controller.nextStep();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();

    if (_controller.isFirstStep) {
      _confirmCancel();
      return;
    }

    _controller.previousStep();
  }

  // Kayıt iptal onayı

  Future<void> _confirmCancel() async {
    if (_isClosing || _isSaving) return;

    _isClosing = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_strings.memberRegistrationCancelTitle),
          content: Text(_strings.memberRegistrationCancelMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(_strings.memberRegistrationContinue),
            ),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        );
      },
    );

    _isClosing = false;

    if (!mounted || confirmed != true) return;

    Navigator.of(context).pop();
  }

  // Kayıt sonucunu oluşturma

  void _saveRegistration() {
    if (_isSaving || !_controller.isLastStep) return;

    FocusScope.of(context).unfocus();

    _isSaving = true;

    final result = _controller.createRegistration(
      gymId: widget.gymId,
      coachId: widget.coachId,
      trainerName: widget.trainerName,
      programName: _strings.memberTrainingProgram,
    );

    Navigator.of(context).pop(result);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
