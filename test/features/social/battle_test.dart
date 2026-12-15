import 'package:gymtactx/features/social/controller/battle_controller.dart';
import 'package:gymtactx/features/social/service/gym_story_service.dart';
import 'package:gymtactx/features/social/service/battle_scoring.dart';
import 'package:gymtactx/features/social/model/gym_story.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'fixtures.dart';

void main() {
  test(
    'valid distinct days, bounds, cancellation, personal cap and rest gaps',
    () {
      final start = DateTime(2024, 1, 1);
      final now = DateTime.now();
      final plan = challenge(
        BattleKind.weekly,
        start: start,
        end: DateTime(2024, 1, 8),
        target: 2,
      );
      final ledger = BattleLedger(plan, 2, start);
      final d = DateTime(2024, 1, 2, 10);
      final w = done(d);
      ledger.ingest([
        done(start),
        done(DateTime(2024, 1, 8)),
        done(d)..status = WorkoutSessionStatus.cancelled,
        done(d)..startedAt = null,
      ], now);
      expect(ledger.progress.earned, 0);
      ledger.ingest([w, w, done(d)], now);
      expect(ledger.progress.fraction, 0.5);
      expect(ledger.ingest([w], now), isFalse);
      ledger.ingest([
        done(DateTime(2024, 1, 6)),
        done(DateTime(2024, 1, 7)),
      ], now);
      expect(ledger.progress.fraction, 1);
      expect(ledger.progress.earned, 2);
    },
  );

  test(
    'program completion, record requires evidence, monthly distinct weeks',
    () {
      final d = DateTime(2024, 1, 1);
      final now = DateTime.now();
      for (final k in [
        BattleKind.program,
        BattleKind.record,
        BattleKind.monthly,
      ]) {
        final plan = challenge(k, start: d, end: DateTime(2024, 2, 1));
        final ledger = BattleLedger(plan, k == BattleKind.record ? 1 : 2, d);
        ledger.ingest([
          done(DateTime(2024, 1, 2)),
          done(DateTime(2024, 1, 4), full: true),
        ], now);
        expect(ledger.progress.earned, k == BattleKind.record ? 0 : 1);
      }
    },
  );

  test(
    'bingo rows columns full board, one credit per day, no inferred rest',
    () {
      final board = BingoBoard(
        columns: 2,
        tasks: const [
          BingoTask.logged,
          BingoTask.planned,
          BingoTask.programGoal,
          BingoTask.rest,
        ],
      );
      expect(board.evaluate({BingoTask.logged, BingoTask.planned}).rows, [0]);
      expect(
        board.evaluate({BingoTask.logged, BingoTask.programGoal}).columns,
        [0],
      );
      expect(board.evaluate(board.cells.toSet()).full, isTrue);
      final start = DateTime(2024);
      final l = BattleLedger(
        challenge(BattleKind.bingo, start: start, board: board),
        1,
        start,
      );
      final w = done(DateTime(2024, 1, 2), full: true);
      l.ingest([w, w], DateTime.now());
      expect(l.progress.bingo!.marked, hasLength(1));
      l.ingest([done(DateTime(2024, 1, 5))], DateTime.now());
      expect(l.progress.bingo!.achieved, isTrue);
      expect(l.progress.bingo!.marked, isNot(contains(BingoTask.rest)));
    },
  );

  for (final kind in [BattleKind.weekly, BattleKind.team]) {
    test('voluntary $kind, individual targets, awards and story', () async {
      final owner = login();
      final guest = login('user_003');
      final friends = SocialService.demo(owner);
      if ((await friends.overview()).relationships.any(
        (r) => r.sender == 'user_003' && r.status == FriendshipStatus.pending,
      )) {
        await friends.changeFriendship('user_003', FriendshipStatus.accepted);
      }
      final a = BattleService.demo(owner);
      final b = BattleService.demo(guest);
      final end = DateTime.now().add(const Duration(milliseconds: 750));
      final id = await a.create(challenge(kind, end: end), {'user_003'});
      Future<GymBattle> read(BattleService s) async =>
          (await s.overview()).battles.singleWhere((e) => e.id == id);
      final invited = await read(b);
      expect(invited.status, BattleStatus.inviting);
      expect(invited.mine, isNull);
      await expectLater(b.act(invited, BattleAction.cancel), denied);
      await b.act(invited, BattleAction.accept);
      expect((await read(a)).status, BattleStatus.active);
      await Future<void>.delayed(const Duration(milliseconds: 25));
      final workout = done(DateTime.now());
      owner.workoutHistory.saveCompleted(workout);
      owner.workoutHistory.saveCompleted(workout);
      final first = await read(a);
      expect(first.mine!.earned, 1);
      expect(first.contributions.containsKey('user_003'), isFalse);
      if (kind == BattleKind.team) expect(first.team!.progress, 0.5);
      guest.workoutHistory.saveCompleted(done(DateTime.now()));
      expect(a.wonChallenge(id), isNull);
      await Future<void>.delayed(
        end.difference(DateTime.now()) + const Duration(milliseconds: 20),
      );
      expect((await read(a)).status, BattleStatus.completed);
      final controller = BattleController(a);
      addTearDown(controller.dispose);
      await controller.refresh();
      await controller.refresh();
      expect(
        controller.battleAwards.where((a) => a.id == 'battle_first'),
        hasLength(1),
      );
      if (kind == BattleKind.team) {
        expect(
          controller.battleAwards.where((a) => a.id == 'battle_team'),
          hasLength(1),
        );
      }
      final card = GymStoryService(owner, battles: controller).build((
        kind: StoryKind.challenge,
        id: id,
        recordId: null,
      ), StoryOptions(theme: AppThemeType.neonLime));
      expect(card.content.kind, StoryKind.challenge);
    });
  }
}
