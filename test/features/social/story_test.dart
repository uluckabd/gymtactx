import 'dart:typed_data';
import 'package:gymtactx/features/social/controller/gym_story_controller.dart';
import 'package:gymtactx/features/social/model/gym_story.dart';
import 'package:gymtactx/features/social/service/gym_story_service.dart';
import 'package:gymtactx/features/social/service/story_export.dart';
import 'package:gymtactx/features/workout/model/workout_personal_record.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'fixtures.dart';

class InvalidImage implements StoryPngEncoder, StoryShareSheet {
  @override
  Future<Uint8List> encode(StoryContent content) async => Uint8List(8);
  @override
  Future<StoryShareResult> openPng(Uint8List png, {Uri? appLink}) =>
      fail('Invalid data must never reach the OS');
}

void main() {
  final defaults = StoryOptions(theme: AppThemeType.neonLime);
  test('all templates and sizes require a saved workout, safe projection', () {
    final user = login();
    final service = GymStoryService(user);
    final w = done(DateTime.now())..note = 'private medical note';
    final source = (kind: StoryKind.workout, id: w.id, recordId: null);
    expect(
      () => service.build(source, defaults),
      throwsA(StoryFailure.invalidSource),
    );
    user.workoutHistory.saveCompleted(w);
    for (final template in StoryTemplate.values) {
      for (final format in StoryFormat.values) {
        final content = service
            .build(
              source,
              StoryOptions(
                theme: AppThemeType.electricBlue,
                template: template,
                format: format,
              ),
            )
            .content;
        expect(content.options.template, template);
        expect(content.options.format, format);
        expect(content.metrics[StoryMetric.sets], 1);
        expect(content.metrics.containsKey(StoryMetric.duration), isFalse);
        expect(content.metrics.toString(), isNot(contains(w.note)));
        expect(content.photo, isNull);
        expect(content.gymName, isNull);
      }
    }
    final redacted = service.build(
      source,
      StoryOptions(
        theme: AppThemeType.carbonWhite,
        metrics: {StoryMetric.sets},
      ),
    );
    expect(redacted.content.metrics, {StoryMetric.sets: 1});
  });

  test('verified personal record and earned badge only', () {
    final session = login();
    final service = GymStoryService(session);
    final w = done(DateTime.now())..status = WorkoutSessionStatus.active;
    final r = WorkoutPersonalRecord(
      exerciseName: 'Row',
      exerciseId: 'row',
      previousWeight: 20,
      currentWeight: 25,
      repetitions: 6,
      recordDate: w.finishedAt!,
    );
    w.capturePersonalRecords([r]);
    w.status = WorkoutSessionStatus.completed;
    session.workoutHistory.saveCompleted(w);
    final story = service.build((
      kind: StoryKind.personalRecord,
      id: w.id,
      recordId: GymStoryService.recordId(r),
    ), defaults);
    expect(story.content.metrics[StoryMetric.records], hasLength(1));
    expect(
      service
          .build((
            kind: StoryKind.badge,
            id: 'first_step',
            recordId: null,
          ), defaults)
          .content
          .kind,
      StoryKind.badge,
    );
    for (final kind in [
      StoryKind.badge,
      StoryKind.teamWorkout,
      StoryKind.challenge,
      StoryKind.weeklyGoal,
      StoryKind.personalRecord,
    ]) {
      expect(
        () => service.build((
          kind: kind,
          id: 'unknown',
          recordId: null,
        ), defaults),
        throwsA(StoryFailure.invalidSource),
      );
    }
  });

  test(
    'external story without gym, PNG failure and session invalidation',
    () async {
      final user = login()
        ..startVerified((accountId: 'a', gymId: '', memberId: ''));
      final w = done(DateTime.now());
      user.workoutHistory.saveCompleted(w);
      final invalid = InvalidImage();
      final controller = GymStoryController(
        GymStoryService(user),
        encoder: invalid,
        shareSheet: invalid,
      );
      addTearDown(controller.dispose);
      controller.prepare((
        kind: StoryKind.workout,
        id: w.id,
        recordId: null,
      ), defaults);
      final preview = controller.preview!;
      await expectLater(
        controller.shareReviewed(preview),
        throwsA(StoryFailure.invalidPng),
      );
      expect(controller.busy, isFalse);
      user.startDemo('antrenor');
      expect(controller.preview, isNull);
      await expectLater(
        controller.shareReviewed(preview),
        throwsA(StoryFailure.stalePreview),
      );
      expect(user.workoutHistory.sessions, isEmpty);
    },
  );
}
