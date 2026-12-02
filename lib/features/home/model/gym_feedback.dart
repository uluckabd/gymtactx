import '../../../product/language/app_strings.dart';

enum GymFeedbackCategory {
  brokenEquipment,
  cleaning,
  ventilation,
  security,
  equipmentRequest,
  other,
}

extension GymFeedbackCategoryExtension on GymFeedbackCategory {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case GymFeedbackCategory.brokenEquipment:
        return strings.brokenEquipment;

      case GymFeedbackCategory.cleaning:
        return strings.cleaningIssue;

      case GymFeedbackCategory.ventilation:
        return strings.ventilationIssue;

      case GymFeedbackCategory.security:
        return strings.securityIssue;

      case GymFeedbackCategory.equipmentRequest:
        return strings.equipmentRequest;

      case GymFeedbackCategory.other:
        return strings.otherSuggestions;
    }
  }
}

enum GymFeedbackStatus { pending, inReview, resolved, rejected }

extension GymFeedbackStatusExtension on GymFeedbackStatus {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case GymFeedbackStatus.pending:
        return strings.feedbackPending;

      case GymFeedbackStatus.inReview:
        return strings.feedbackInReview;

      case GymFeedbackStatus.resolved:
        return strings.feedbackResolved;

      case GymFeedbackStatus.rejected:
        return strings.feedbackRejected;
    }
  }
}

class GymFeedback {
  const GymFeedback({
    required this.id,
    required this.gymId,
    required this.memberId,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.status = GymFeedbackStatus.pending,
    this.equipmentId,
    this.managementResponse,
    this.updatedAt,
    this.imagePaths = const [],
  });

  final String id;
  final String gymId;
  final String memberId;

  final String title;
  final String description;

  final GymFeedbackCategory category;
  final GymFeedbackStatus status;

  final String? equipmentId;
  final String? managementResponse;

  final DateTime createdAt;
  final DateTime? updatedAt;

  final List<String> imagePaths;

  bool get isResolved => status == GymFeedbackStatus.resolved;

  GymFeedback copyWith({
    GymFeedbackStatus? status,
    String? managementResponse,
    DateTime? updatedAt,
  }) {
    return GymFeedback(
      id: id,
      gymId: gymId,
      memberId: memberId,
      title: title,
      description: description,
      category: category,
      createdAt: createdAt,
      equipmentId: equipmentId,
      imagePaths: imagePaths,
      status: status ?? this.status,
      managementResponse: managementResponse ?? this.managementResponse,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
