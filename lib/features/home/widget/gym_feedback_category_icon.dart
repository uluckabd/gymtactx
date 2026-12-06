import 'package:flutter/material.dart';

import '../model/gym_feedback.dart';

IconData gymFeedbackCategoryIcon(GymFeedbackCategory category) {
  switch (category) {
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
