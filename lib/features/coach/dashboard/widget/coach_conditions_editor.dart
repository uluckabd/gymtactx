import 'package:flutter/material.dart';
import 'package:gymtactx/features/home/model/gym_conditions.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachConditionsEditor {
  const CoachConditionsEditor._();

  static const _strings = AppStrings();

  // Sıcaklık düzenleme

  static Future<double?> editTemperature(
    BuildContext context,
    double? currentValue,
  ) {
    return _showNumberDialog(
      context,
      title: _strings.coachEditTemperature,
      currentValue: currentValue,
      unit: _strings.temperatureUnit,
      validator: (value) {
        if (value == null || !value.isFinite) {
          return _strings.coachInvalidTemperature;
        }

        return null;
      },
    );
  }

  // Nem düzenleme

  static Future<double?> editHumidity(
    BuildContext context,
    double? currentValue,
  ) {
    return _showNumberDialog(
      context,
      title: _strings.coachEditHumidity,
      currentValue: currentValue,
      unit: '%',
      validator: (value) {
        if (value == null || !value.isFinite || value < 0 || value > 100) {
          return _strings.coachInvalidHumidity;
        }

        return null;
      },
    );
  }

  // Ortak sayısal düzenleme penceresi

  static Future<double?> _showNumberDialog(
    BuildContext context, {
    required String title,
    required double? currentValue,
    required String unit,
    required String? Function(double?) validator,
  }) {
    final formKey = GlobalKey<FormState>();

    double? draftValue = currentValue;

    return showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: currentValue?.toString() ?? '',
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(suffixText: unit),
              onChanged: (value) {
                draftValue = double.tryParse(value.trim().replaceAll(',', '.'));
              },
              validator: (value) {
                final number = double.tryParse(
                  (value ?? '').trim().replaceAll(',', '.'),
                );

                return validator(number);
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(_strings.coachCancelChanges),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.pop(dialogContext, draftValue);
              },
              child: Text(_strings.coachSaveChanges),
            ),
          ],
        );
      },
    );
  }

  // Hava kalitesi ve havalandırma

  static Future<({GymAirQuality quality, bool? ventilation})?> editAirQuality(
    BuildContext context,
    GymConditions conditions,
  ) {
    var quality = conditions.airQuality;
    var ventilation = conditions.isVentilationActive;

    return showDialog<({GymAirQuality quality, bool? ventilation})>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(_strings.coachEditAirQuality),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<GymAirQuality>(
                    value: quality,
                    isExpanded: true,
                    items: GymAirQuality.values.map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(_qualityTitle(item)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setDialogState(() {
                        quality = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<bool>(
                    value: ventilation,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _strings.coachVentilation,
                    ),
                    hint: Text(_strings.coachUnknownCondition),
                    items: [
                      DropdownMenuItem(
                        value: true,
                        child: Text(_strings.ventilationActive),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text(_strings.ventilationInactive),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        ventilation = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: Text(_strings.coachCancelChanges),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, (
                      quality: quality,
                      ventilation: ventilation,
                    ));
                  },
                  child: Text(_strings.coachSaveChanges),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static String _qualityTitle(GymAirQuality quality) {
    switch (quality) {
      case GymAirQuality.good:
        return _strings.good;

      case GymAirQuality.moderate:
        return _strings.moderateAirQuality;

      case GymAirQuality.poor:
        return _strings.poorAirQuality;

      case GymAirQuality.unknown:
        return _strings.coachUnknownCondition;
    }
  }

  // Temizlik tarihi ve saati

  static Future<DateTime?> editCleaningTime(
    BuildContext context,
    DateTime? currentValue,
  ) async {
    final now = DateTime.now();

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentValue ?? now),
      helpText: _strings.coachEditCleaning,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selectedTime == null || !context.mounted) {
      return null;
    }

    final today = DateTime.now();

    final cleaningDateTime = DateTime(
      today.year,
      today.month,
      today.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (cleaningDateTime.isAfter(today)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_strings.coachFutureCleaningError)),
      );

      return null;
    }

    return cleaningDateTime;
  }
}
