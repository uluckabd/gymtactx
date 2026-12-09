import 'package:gymtactx/features/coach/profile/model/coach_professional_item.dart';

class CoachProfile {
  CoachProfile({
    required this.id,
    required this.gymId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gymName,
    Iterable<CoachProfessionalItem> specializations = const [],
    Iterable<CoachProfessionalItem> certifications = const [],
    this.biography = '',
    this.phoneNumber = '',
    this.profileImageUrl,
  }) : specializations = List.unmodifiable(specializations),
       certifications = List.unmodifiable(certifications);

  final String id;
  final String gymId;

  final String firstName;
  final String lastName;
  final String email;
  final String gymName;

  final List<CoachProfessionalItem> specializations;
  final List<CoachProfessionalItem> certifications;

  final String biography;
  final String phoneNumber;
  final String? profileImageUrl;

  String get fullName => '$firstName $lastName'.trim();

  String get specialization =>
      specializations.map((item) => item.title).join(', ');

  CoachProfile copyWith({
    String? firstName,
    String? lastName,
    String? email,
    List<CoachProfessionalItem>? specializations,
    List<CoachProfessionalItem>? certifications,
    String? biography,
    String? phoneNumber,
    String? profileImageUrl,
  }) {
    return CoachProfile(
      id: id,
      gymId: gymId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      gymName: gymName,
      specializations: specializations ?? this.specializations,
      certifications: certifications ?? this.certifications,
      biography: biography ?? this.biography,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
