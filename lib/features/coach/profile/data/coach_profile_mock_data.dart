import 'package:gymtactx/features/coach/profile/model/coach_professional_item.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';

class CoachProfileMockData {
  CoachProfileMockData._();

  static CoachProfile getProfile({
    required String coachId,
    required String gymId,
  }) {
    return CoachProfile(
      id: coachId,
      gymId: gymId,
      firstName: 'Demo',
      lastName: 'Antrenör',
      email: 'demo@gymtactx.com',
      gymName: 'Demo Spor Salonu',
      specializations: const [
        CoachProfessionalItem(id: 'specialization_001', title: 'Fitness'),
        CoachProfessionalItem(
          id: 'specialization_002',
          title: 'Kuvvet Antrenmanı',
        ),
      ],

      certifications: const [
        CoachProfessionalItem(
          id: 'certification_001',
          title: 'Personal Trainer',
          issuer: 'Demo Eğitim Kurumu',
        ),
      ],
      biography: 'Fitness ve kuvvet antrenmanları üzerine çalışıyorum.',
    );
  }
}
