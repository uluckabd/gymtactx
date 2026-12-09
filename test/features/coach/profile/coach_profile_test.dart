import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';
import 'package:gymtactx/features/coach/profile/model/coach_professional_item.dart';

void main() {
  late CoachProfile profile;

  setUp(() {
    profile = CoachProfile(
      id: 'coach_1',
      gymId: 'gym_1',
      firstName: 'Ahmet',
      lastName: 'Yılmaz',
      email: 'ahmet@example.com',
      gymName: 'Demo Spor Salonu',
    );
  });

  group('CoachProfile', () {
    test('Ad ve soyad doğru birleştirilmeli', () {
      expect(profile.fullName, 'Ahmet Yılmaz');
    });

    test('Profil bilgileri güncellenebilmeli', () {
      final updated = profile.copyWith(firstName: 'Mehmet');

      expect(updated.firstName, 'Mehmet');
      expect(profile.firstName, 'Ahmet');
    });

    test('Profil güncellenirken kimlikler korunmalı', () {
      final updated = profile.copyWith(firstName: 'Mehmet');

      expect(updated.id, profile.id);
      expect(updated.gymId, profile.gymId);
      expect(updated.gymName, profile.gymName);
    });

    test('Dinamik uzmanlık alanı eklenebilmeli', () {
      final updated = profile.copyWith(
        specializations: const [
          CoachProfessionalItem(id: 'specialization_1', title: 'Fitness'),
          CoachProfessionalItem(id: 'specialization_2', title: 'Pilates'),
        ],
      );

      expect(updated.specializations.length, 2);
      expect(updated.specialization, 'Fitness, Pilates');
    });

    test('Dinamik sertifika eklenebilmeli', () {
      final updated = profile.copyWith(
        certifications: const [
          CoachProfessionalItem(
            id: 'certificate_1',
            title: 'Personal Trainer',
            issuer: 'Eğitim Kurumu',
          ),
        ],
      );

      expect(updated.certifications.length, 1);
    });

    test('Uzmanlık listesi dışarıdan değiştirilememeli', () {
      expect(
        () => profile.specializations.add(
          const CoachProfessionalItem(id: 'specialization_1', title: 'Fitness'),
        ),
        throwsUnsupportedError,
      );
    });

    test('Sertifika listesi dışarıdan değiştirilememeli', () {
      expect(() => profile.certifications.clear(), throwsUnsupportedError);
    });

    test('Kişisel bilgiler güncellenirken uzmanlıklar korunmalı', () {
      final updated = profile.copyWith(
        specializations: const [
          CoachProfessionalItem(id: 'specialization_1', title: 'Fitness'),
        ],
      );

      final edited = updated.copyWith(firstName: 'Mehmet');

      expect(edited.specializations.length, 1);
      expect(edited.specialization, 'Fitness');
    });
  });
}
