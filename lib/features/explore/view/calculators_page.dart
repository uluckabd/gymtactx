import 'package:flutter/material.dart';
import 'package:gymtactx/product/formatting/decimal_input.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/fitness_calculator_type.dart';
import '../service/fitness_calculator_service.dart';

class CalculatorsPage extends StatefulWidget {
  const CalculatorsPage({super.key});

  @override
  State<CalculatorsPage> createState() => _CalculatorsPageState();
}

class _CalculatorsPageState extends State<CalculatorsPage> {
  final AppStrings _strings = const AppStrings();

  final FitnessCalculatorService _service = const FitnessCalculatorService();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _weightController = TextEditingController();

  final TextEditingController _heightController = TextEditingController();

  final TextEditingController _ageController = TextEditingController();

  final TextEditingController _calorieController = TextEditingController();

  final TextEditingController _liftedWeightController = TextEditingController();

  final TextEditingController _repetitionController = TextEditingController();

  FitnessCalculatorType _selectedType = FitnessCalculatorType.calories;

  CalculatorGender _selectedGender = CalculatorGender.male;

  ActivityLevel _selectedActivity = ActivityLevel.moderatelyActive;

  final ValueNotifier<({double protein, double fat})> _macroPercentages =
      ValueNotifier((protein: 30.0, fat: 25.0));
  final ValueNotifier<int> _resultRevision = ValueNotifier(0);

  double get _proteinPercentage => _macroPercentages.value.protein;
  double get _fatPercentage => _macroPercentages.value.fat;

  double get _carbohydratePercentage =>
      100 - _proteinPercentage - _fatPercentage;

  CalorieResult? _calorieResult;
  MacroResult? _macroResult;

  double? _bmiResult;
  double? _oneRepMaxResult;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _calorieController.dispose();
    _liftedWeightController.dispose();
    _repetitionController.dispose();
    _macroPercentages.dispose();
    _resultRevision.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.calculators)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            FadeSlideAnimation(child: _buildHeader()),
            const SizedBox(height: 20),
            _buildCalculatorGrid(),
            const SizedBox(height: 24),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildCalculatorForm(),
            ),
            const SizedBox(height: 20),
            ValueListenableBuilder<int>(
              valueListenable: _resultRevision,
              builder: (context, revision, child) => _buildAnimatedResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.calculatorsTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.calculatorsDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculatorGrid() {
    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 146,
      ),
      itemCount: FitnessCalculatorType.values.length,
      itemBuilder: (context, index) {
        final FitnessCalculatorType type = FitnessCalculatorType.values[index];

        return FadeSlideAnimation(
          key: ValueKey(type),
          delay: AppAnimationDuration.staggerInterval * (index + 1),
          child: ScaleTapAnimation(
            pressedScale: 0.95,
            child: _CalculatorTypeCard(
              title: type.title,
              description: type.description,
              icon: _getCalculatorIcon(type),
              isSelected: _selectedType == type,
              onTap: () => _selectCalculator(type),
            ),
          ),
        );
      },
    );
  }

  IconData _getCalculatorIcon(FitnessCalculatorType type) {
    switch (type) {
      case FitnessCalculatorType.calories:
        return Icons.local_fire_department_rounded;

      case FitnessCalculatorType.bmi:
        return Icons.monitor_weight_outlined;

      case FitnessCalculatorType.macros:
        return Icons.pie_chart_outline_rounded;

      case FitnessCalculatorType.oneRepMax:
        return Icons.fitness_center_rounded;
    }
  }

  Widget _buildCalculatorForm() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedType.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSize(
              duration: _motionDuration(AppAnimationDuration.normal),
              curve: AppAnimationCurve.smooth,
              alignment: Alignment.topCenter,
              child: FadeSlideAnimation(
                key: ValueKey(_selectedType),
                duration: AppAnimationDuration.normal,
                child: _buildSelectedFields(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(_strings.calculate),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedFields() {
    switch (_selectedType) {
      case FitnessCalculatorType.calories:
        return _buildCalorieFields();

      case FitnessCalculatorType.bmi:
        return _buildBmiFields();

      case FitnessCalculatorType.macros:
        return _buildMacroFields();

      case FitnessCalculatorType.oneRepMax:
        return _buildOneRepMaxFields();
    }
  }

  // Günlük kalori alanları

  Widget _buildCalorieFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNotice(_strings.adultCalculatorNotice),
        const SizedBox(height: 16),
        _buildGenderSelector(),
        const SizedBox(height: 16),
        _CalculatorNumberField(
          controller: _ageController,
          label: _strings.age,
          min: 18,
          max: 100,
          shouldAcceptOnlyIntegers: true,
          onChanged: _clearResults,
        ),
        const SizedBox(height: 16),
        _buildBodyMeasurementFields(),
        const SizedBox(height: 16),
        _buildActivitySelector(),
      ],
    );
  }

  Widget _buildGenderSelector() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.formulaSex, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: CalculatorGender.values.map((gender) {
            return ScaleTapAnimation(
              pressedScale: 0.94,
              child: ChoiceChip(
                label: Text(gender.title),
                selected: _selectedGender == gender,
                onSelected: (_) {
                  if (_selectedGender == gender) return;
                  setState(() {
                    _selectedGender = gender;
                    _calorieResult = null;
                  });
                },
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActivitySelector() {
    return InputDecorator(
      decoration: InputDecoration(labelText: _strings.activityLevel),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ActivityLevel>(
          value: _selectedActivity,
          isExpanded: true,
          isDense: true,
          items: ActivityLevel.values
              .map(
                (activity) => DropdownMenuItem<ActivityLevel>(
                  value: activity,
                  child: Text(activity.title, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value == null || value == _selectedActivity) return;

            setState(() {
              _selectedActivity = value;
              _calorieResult = null;
            });
          },
        ),
      ),
    );
  }

  // Kilo ve boy alanları

  Widget _buildBodyMeasurementFields() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _CalculatorNumberField(
            controller: _weightController,
            label: _strings.weight,
            suffix: _strings.kilogram,
            min: 20,
            max: 500,
            onChanged: _clearResults,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CalculatorNumberField(
            controller: _heightController,
            label: _strings.height,
            suffix: _strings.centimeter,
            min: 80,
            max: 250,
            onChanged: _clearResults,
          ),
        ),
      ],
    );
  }

  // BMI alanları

  Widget _buildBmiFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNotice(_strings.adultCalculatorNotice),
        const SizedBox(height: 16),
        _buildBodyMeasurementFields(),
        const SizedBox(height: 16),
        _buildNotice(_strings.bmiNotice),
      ],
    );
  }

  // Makro besin alanları

  Widget _buildMacroFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CalculatorNumberField(
          controller: _calorieController,
          label: _strings.dailyCalories,
          suffix: _strings.kcal,
          min: 1,
          max: 15000,
          onChanged: _clearResults,
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<({double protein, double fat})>(
          valueListenable: _macroPercentages,
          builder: (context, percentages, child) {
            return Column(
              children: [
                _buildMacroSlider(
                  title: _strings.protein,
                  value: percentages.protein,
                  min: 10,
                  max: 35,
                  divisions: 5,
                  onChanged: (value) => _updateMacroPercentages(protein: value),
                ),
                _buildMacroSlider(
                  title: _strings.fat,
                  value: percentages.fat,
                  min: 20,
                  max: 35,
                  divisions: 3,
                  onChanged: (value) => _updateMacroPercentages(fat: value),
                ),
                _buildMacroPercentageRow(
                  title: _strings.carbohydrate,
                  value: _carbohydratePercentage,
                ),
                const SizedBox(height: 16),
                _buildMacroDistributionBar(),
              ],
            );
          },
        ),
      ],
    );
  }

  void _updateMacroPercentages({double? protein, double? fat}) {
    final current = _macroPercentages.value;
    final next = (protein: protein ?? current.protein, fat: fat ?? current.fat);
    if (current == next) return;

    _macroPercentages.value = next;
    _clearResults();
  }

  Widget _buildMacroSlider({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      children: [
        _buildMacroPercentageRow(title: title, value: value),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: _strings.formatPercentage(value.round()),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildMacroPercentageRow({
    required String title,
    required double value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(title)),
        Text(
          _strings.formatPercentage(value.round()),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroDistributionBar() {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 12,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: colorScheme.tertiary),
                AnimatedPositioned(
                  duration: _motionDuration(AppAnimationDuration.fast),
                  curve: AppAnimationCurve.standard,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: width * (100 - _fatPercentage) / 100,
                  child: ColoredBox(color: colorScheme.secondary),
                ),
                AnimatedPositioned(
                  duration: _motionDuration(AppAnimationDuration.fast),
                  curve: AppAnimationCurve.standard,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: width * _proteinPercentage / 100,
                  child: ColoredBox(color: colorScheme.primary),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // 1RM alanları

  Widget _buildOneRepMaxFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CalculatorNumberField(
          controller: _liftedWeightController,
          label: _strings.liftedWeight,
          suffix: _strings.kilogram,
          min: 0.1,
          max: 1000,
          onChanged: _clearResults,
        ),
        const SizedBox(height: 16),
        _CalculatorNumberField(
          controller: _repetitionController,
          label: _strings.repetitionRange(1, 10),
          min: 1,
          max: 10,
          shouldAcceptOnlyIntegers: true,
          onChanged: _clearResults,
        ),
        const SizedBox(height: 16),
        _buildNotice(_strings.oneRepMaxNotice),
      ],
    );
  }

  Widget _buildNotice(String message) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  // Hesaplama işlemleri

  void _calculate() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    switch (_selectedType) {
      case FitnessCalculatorType.calories:
        _calculateCalories();
        break;

      case FitnessCalculatorType.bmi:
        _calculateBmi();
        break;

      case FitnessCalculatorType.macros:
        _calculateMacros();
        break;

      case FitnessCalculatorType.oneRepMax:
        _calculateOneRepMax();
        break;
    }
  }

  void _calculateCalories() {
    final CalorieResult result = _service.calculateCalories(
      weight: _readNumber(_weightController),
      height: _readNumber(_heightController),
      age: _readNumber(_ageController).toInt(),
      gender: _selectedGender,
      activityLevel: _selectedActivity,
    );

    if (result.restingEnergy <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.invalidCalculatorInput)));
      return;
    }

    _calorieResult = result;
    _resultRevision.value++;
  }

  void _calculateBmi() {
    _bmiResult = _service.calculateBmi(
      weight: _readNumber(_weightController),
      height: _readNumber(_heightController),
    );
    _resultRevision.value++;
  }

  void _calculateMacros() {
    _macroResult = _service.calculateMacros(
      calories: _readNumber(_calorieController),
      proteinPercentage: _proteinPercentage,
      carbohydratePercentage: _carbohydratePercentage,
      fatPercentage: _fatPercentage,
    );
    _resultRevision.value++;
  }

  void _calculateOneRepMax() {
    _oneRepMaxResult = _service.calculateOneRepMax(
      weight: _readNumber(_liftedWeightController),
      repetitions: _readNumber(_repetitionController).toInt(),
    );
    _resultRevision.value++;
  }

  double _readNumber(TextEditingController controller) {
    return parseDecimalInput(controller.text.trim());
  }

  // Hesaplama sonuçları

  Duration _motionDuration(Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }

  bool get _hasResult {
    switch (_selectedType) {
      case FitnessCalculatorType.calories:
        return _calorieResult != null;
      case FitnessCalculatorType.bmi:
        return _bmiResult != null;
      case FitnessCalculatorType.macros:
        return _macroResult != null;
      case FitnessCalculatorType.oneRepMax:
        return _oneRepMaxResult != null;
    }
  }

  Widget _buildAnimatedResults() {
    return AnimatedSize(
      duration: _motionDuration(AppAnimationDuration.normal),
      curve: AppAnimationCurve.smooth,
      alignment: Alignment.topCenter,
      child: _hasResult
          ? FadeSlideAnimation(
              key: ValueKey(_selectedType),
              child: _buildResults(),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildResults() {
    switch (_selectedType) {
      case FitnessCalculatorType.calories:
        return _buildCalorieResult();

      case FitnessCalculatorType.bmi:
        return _buildBmiResult();

      case FitnessCalculatorType.macros:
        return _buildMacroResult();

      case FitnessCalculatorType.oneRepMax:
        return _buildOneRepMaxResult();
    }
  }

  Widget _buildCalorieResult() {
    final CalorieResult? result = _calorieResult;

    if (result == null) {
      return const SizedBox.shrink();
    }

    return _buildResultCard(
      children: [
        _CalculatorResultItem(
          title: _strings.restingEnergy,
          value: result.restingEnergy.toDouble(),
          decimalPlaces: 0,
          unit: _strings.kcal,
        ),
        const Divider(),
        _CalculatorResultItem(
          title: _strings.dailyEnergy,
          value: result.dailyEnergy.toDouble(),
          decimalPlaces: 0,
          unit: _strings.kcal,
        ),
      ],
    );
  }

  Widget _buildBmiResult() {
    final double? result = _bmiResult;

    if (result == null) {
      return const SizedBox.shrink();
    }

    return _buildResultCard(
      children: [
        _CalculatorResultItem(
          title: _strings.bmiCalculator,
          value: result.toDouble(),
          decimalPlaces: 1,
          unit: _strings.bmiUnit,
        ),
      ],
    );
  }

  Widget _buildMacroResult() {
    final MacroResult? result = _macroResult;

    if (result == null) {
      return const SizedBox.shrink();
    }

    return _buildResultCard(
      children: [
        _CalculatorResultItem(
          title: _strings.protein,
          value: result.proteinGrams.toDouble(),
          decimalPlaces: 1,
          unit: _strings.gram,
        ),
        const Divider(),
        _CalculatorResultItem(
          title: _strings.carbohydrate,
          value: result.carbohydrateGrams.toDouble(),
          decimalPlaces: 1,
          unit: _strings.gram,
        ),
        const Divider(),
        _CalculatorResultItem(
          title: _strings.fat,
          value: result.fatGrams.toDouble(),
          decimalPlaces: 1,
          unit: _strings.gram,
        ),
      ],
    );
  }

  Widget _buildOneRepMaxResult() {
    final double? result = _oneRepMaxResult;

    if (result == null) {
      return const SizedBox.shrink();
    }

    return _buildResultCard(
      children: [
        _CalculatorResultItem(
          title: _strings.oneRepMaxCalculator,
          value: result.toDouble(),
          decimalPlaces: 1,
          unit: _strings.kilogram,
        ),
      ],
    );
  }

  Widget _buildResultCard({required List<Widget> children}) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _strings.calculationResult,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
          const SizedBox(height: 16),
          _buildNotice(_strings.calculatorDisclaimer),
        ],
      ),
    );
  }

  void _selectCalculator(FitnessCalculatorType type) {
    if (_selectedType == type) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _selectedType = type;
      _resetResults();
    });
  }

  void _clearResults() {
    if (!_hasResult) return;
    _resetResults();
    _resultRevision.value++;
  }

  void _resetResults() {
    _calorieResult = null;
    _macroResult = null;
    _bmiResult = null;
    _oneRepMaxResult = null;
  }
}

// Hesaplayıcı seçim kartı

class _CalculatorTypeCard extends StatelessWidget {
  const _CalculatorTypeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: isSelected ? 1.0 : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          curve: AppAnimationCurve.smooth,
          builder: (context, selection, child) {
            return Ink(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Color.lerp(
                    theme.colorScheme.outline,
                    theme.colorScheme.primary,
                    selection,
                  )!,
                  width: 1 + selection * 0.5,
                ),
              ),
              child: child,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppAnimationDuration.normal,
                curve: AppAnimationCurve.smooth,
                child: Icon(icon, color: theme.colorScheme.primary, size: 28),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Sayısal veri giriş alanı

class _CalculatorNumberField extends StatelessWidget {
  const _CalculatorNumberField({
    required this.controller,
    required this.label,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix,
    this.shouldAcceptOnlyIntegers = false,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;

  final double min;
  final double max;
  final bool shouldAcceptOnlyIntegers;

  final VoidCallback onChanged;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(
        decimal: !shouldAcceptOnlyIntegers,
      ),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: _validate,
      onChanged: (_) => onChanged(),
    );
  }

  String? _validate(String? value) {
    final double? number = tryParseDecimalInput((value ?? '').trim());

    if (number == null || !number.isFinite || number < min || number > max) {
      return _strings.invalidCalculatorInput;
    }

    if (shouldAcceptOnlyIntegers && number != number.roundToDouble()) {
      return _strings.invalidCalculatorInput;
    }

    return null;
  }
}

// Hesaplama sonucu

class _CalculatorResultItem extends StatelessWidget {
  const _CalculatorResultItem({
    required this.title,
    required this.value,
    required this.unit,
    required this.decimalPlaces,
  });

  final String title;
  final double value;
  final String unit;
  final int decimalPlaces;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: MediaQuery.disableAnimationsOf(context) ? value : 0,
                    end: value,
                  ),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppAnimationDuration.progress,
                  curve: AppAnimationCurve.entrance,
                  builder: (context, animatedValue, child) {
                    return Text(
                      const AppStrings().formatNumber(
                        animatedValue,
                        decimalPlaces: decimalPlaces,
                      ),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(unit, style: theme.textTheme.bodySmall),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
