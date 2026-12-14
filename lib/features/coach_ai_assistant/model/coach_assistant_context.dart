import '../../auth/data/demo_account.dart';
import '../../auth/session/app_session.dart';

enum AssistantCategory { athlete, machine, gym }

enum AssistantCoverage { sufficient, partial, missing, failed, unavailable }

enum AssistantIssue { unavailable, loadFailed, incomplete, missing, accessDenied }

/// Local scope only. Remote sources must enforce coach assignments server-side.
final class CoachAssistantScope {
  CoachAssistantScope(this._session, this.gymId, this.coachId)
      : generation = _session.generation,
        isDemo = _session.kind == SessionKind.demo {
    check();
  }

  final AppSession _session;
  final String gymId, coachId;
  final int generation;
  final bool isDemo;

  bool matches(AppSession session) => identical(session, _session) && active;

  void watchSession(void Function() listener) => _session.addListener(listener);
  void unwatchSession(void Function() listener) => _session.removeListener(listener);

  bool get active {
    final identity = _session.identity;
    return _session.isCurrent(generation) &&
        identity != null &&
        identity.gymId == gymId &&
        gymId.trim().isNotEmpty &&
        coachId.trim().isNotEmpty &&
        (isDemo
            ? _session.kind == SessionKind.demo &&
                gymId == AppSession.demoIdentity.gymId &&
                identity.accountId == DemoAccount.coachUsername &&
                coachId == DemoAccount.coachId
            : _session.kind == SessionKind.verified &&
                identity.accountId == coachId);
  }

  void check() {
    if (!active) throw StateError('Inactive assistant scope');
  }
}

typedef AthleteSummary = ({
  String memberId,
  DateTime analyzedAt,
  DateTime? lastWorkoutAt,
  int sessions28Days,
  double? attendancePercent,
});

final class AthleteOverview {
  AthleteOverview(Iterable<String> members, Iterable<AthleteSummary> summaries)
      : authorizedIds = Set.unmodifiable(members),
        athletes = List.unmodifiable(summaries) {
    if (athletes.any((a) => !authorizedIds.contains(a.memberId))) {
      throw StateError('Unassigned member');
    }
  }

  final Set<String> authorizedIds;
  final List<AthleteSummary> athletes;
}

typedef AssistantMaintenance = ({String id, DateTime scheduledAt});

typedef MachineSummary = ({
  String machineId,
  double? utilization,
  double? riskScore,
  DateTime? lastUsedAt,
  DateTime? recommendedMaintenanceAt,
  List<AssistantMaintenance> upcoming,
  List<String> openFaultIds,
  List<({DateTime date, Duration? expectedUsage})> forecast,
});

typedef GymSummary = ({
  int occupancy,
  int capacity,
  bool isOpen,
  DateTime? forecastGeneratedAt,
  Map<int, double> hourlyPercent,
});

final class AssistantResult<T> {
  AssistantResult(this.scope, this.coverage, {T? data, this.updatedAt, this.issue})
      : _data = data;

  final CoachAssistantScope scope;
  final AssistantCoverage coverage;
  final AssistantIssue? issue;
  final DateTime? updatedAt;
  final T? _data;
  T? get data => scope.active ? _data : null;
}

final class CoachAssistantContext {
  CoachAssistantContext({
    required this.scope,
    required this.reference,
    this.athletes,
    this.machines,
    this.gym,
  }) {
    scope.check();
    for (final result in [athletes, machines, gym]) {
      if (result != null && !identical(result.scope, scope)) {
        throw StateError('Mixed assistant scopes');
      }
    }
  }

  final CoachAssistantScope scope;
  final DateTime reference;
  final AssistantResult<AthleteOverview>? athletes;
  final AssistantResult<List<MachineSummary>>? machines;
  final AssistantResult<GymSummary>? gym;
}
