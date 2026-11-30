import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/body_measurement.dart';

class MeasurementBottomSheet extends StatefulWidget {
  const MeasurementBottomSheet({super.key, required this.initialType});

  final MeasurementType initialType;

  @override
  State<MeasurementBottomSheet> createState() => _MeasurementBottomSheetState();
}

class _MeasurementBottomSheetState extends State<MeasurementBottomSheet> {
  final _strings = const AppStrings();

  final _formKey = GlobalKey<FormState>();
  final _measurementController = TextEditingController();
  final _measurementFocusNode = FocusNode();

  final _overlayController = OverlayPortalController();
  final _layerLink = LayerLink();

  final double _horizontalPadding = 24;
  final double _verticalPadding = 16;
  final double _inputSpacing = 16;
  final double _sectionSpacing = 24;
  final double _buttonHeight = 52;

  late MeasurementType _selectedType;

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  bool _isFormSubmitted = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: _buildBody());
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding,
        _verticalPadding,
        _horizontalPadding,
        _verticalPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      autovalidateMode: _validationMode,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: _sectionSpacing),
          _buildMeasurementTypeField(),
          SizedBox(height: _inputSpacing),
          _buildMeasurementValueField(),
          SizedBox(height: _inputSpacing),
          _buildDateField(),
          SizedBox(height: _sectionSpacing),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.newMeasurement,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        IconButton(onPressed: _handleClose, icon: const Icon(Icons.close)),
      ],
    );
  }

  Widget _buildMeasurementTypeField() {
    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: _buildMeasurementOverlay,
        child: InkWell(
          onTap: _overlayController.toggle,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: _strings.measurementType,
              prefixIcon: const Icon(Icons.straighten),
              suffixIcon: const Icon(Icons.keyboard_arrow_down),
            ),
            child: Text(_selectedType.title),
          ),
        ),
      ),
    );
  }

  Widget _buildMeasurementOverlay(BuildContext context) {
    final double width =
        MediaQuery.sizeOf(context).width - (_horizontalPadding * 2);

    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomLeft,
        followerAnchor: Alignment.topLeft,
        offset: const Offset(0, 4),
        child: Material(
          elevation: 8,
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 150,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              primary: false,
              itemCount: MeasurementType.values.length,
              itemBuilder: (context, index) {
                return _buildMeasurementOption(MeasurementType.values[index]);
              },
            ),
          ),
        ),
      ),
    );
  }

  RoundedRectangleBorder _buildMeasurementBorder() {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: Theme.of(context).colorScheme.outline),
    );
  }

  Widget _buildMeasurementOption(MeasurementType type) {
    return ListTile(
      title: Text(type.title),
      selected: _selectedType == type,
      selectedColor: Theme.of(context).colorScheme.primary,
      trailing: _selectedType == type ? const Icon(Icons.check) : null,
      onTap: () {
        _handleTypeChanged(type);
        _overlayController.hide();
      },
    );
  }

  Widget _buildMeasurementValueField() {
    return TextFormField(
      controller: _measurementController,
      focusNode: _measurementFocusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      validator: _validateMeasurement,
      onFieldSubmitted: _submitMeasurement,
      decoration: InputDecoration(
        labelText: _strings.measurementValue,
        prefixIcon: const Icon(Icons.numbers),
        suffixText: _selectedType.unit,
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _handleDateSelection,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: _strings.measurementDate,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
        child: Text(_formatDate(_selectedDate)),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      height: _buttonHeight,
      child: ElevatedButton(onPressed: _handleSave, child: Text(_strings.save)),
    );
  }

  // Form doğrulama işlemleri

  AutovalidateMode get _validationMode {
    if (_isFormSubmitted) {
      return AutovalidateMode.onUserInteraction;
    } else {
      return AutovalidateMode.disabled;
    }
  }

  String? _validateMeasurement(String? value) {
    final String input = (value ?? '').trim();

    if (input.isEmpty) {
      return _strings.measurementRequired;
    }

    final double? measurement = _parseMeasurement(input);

    if (measurement == null || !measurement.isFinite || measurement <= 0) {
      return _strings.invalidMeasurement;
    }

    return null;
  }

  double? _parseMeasurement(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  // Ölçüm türü işlemleri

  void _handleTypeChanged(MeasurementType? type) {
    if (type == null || type == _selectedType) {
      return;
    }

    setState(() {
      _selectedType = type;
      _measurementController.clear();
      _isFormSubmitted = false;
      _formKey.currentState?.reset();
    });
  }

  // Tarih işlemleri

  Future<void> _handleDateSelection() async {
    FocusScope.of(context).unfocus();

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (!mounted || pickedDate == null) {
      return;
    }

    setState(() {
      _selectedDate = pickedDate;
    });
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  // Kaydetme işlemleri

  void _submitMeasurement(String value) {
    FocusScope.of(context).unfocus();
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();

    setState(() {
      _isFormSubmitted = true;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final double? value = _parseMeasurement(_measurementController.text);

    if (value == null) {
      return;
    }

    final BodyMeasurement measurement = BodyMeasurement(
      type: _selectedType,
      value: value,
      date: _selectedDate,
    );

    Navigator.of(context).pop(measurement);
  }

  void _handleClose() {
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _measurementController.dispose();
    _measurementFocusNode.dispose();
    super.dispose();
  }
}
