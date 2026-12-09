enum CoachProfessionalItemType { specialization, certification }

class CoachProfessionalItem {
  const CoachProfessionalItem({
    required this.id,
    required this.title,
    this.issuer = '',
  });

  final String id;
  final String title;
  final String issuer;

  CoachProfessionalItem copyWith({String? title, String? issuer}) {
    return CoachProfessionalItem(
      id: id,
      title: title ?? this.title,
      issuer: issuer ?? this.issuer,
    );
  }
}
