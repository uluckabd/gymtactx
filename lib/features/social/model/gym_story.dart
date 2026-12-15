import 'package:flutter/material.dart' show IconData, Icons;

import '../../../product/language/app_strings.dart';
import '../../../product/theme/app_theme.dart';
import '../../../product/theme/app_theme_palette.dart';
import '../../../product/theme/app_theme_type.dart';

enum StoryKind {
  workout, personalRecord, weeklyGoal, monthlySummary, badge,
  teamWorkout, challenge,
}

enum StoryTemplate {
  minimal, neonPerformance, personalRecord, achievement, teamWorkout,
}

enum StoryFormat {
  story(1080, 1920),
  square(1080, 1080);

  const StoryFormat(this.width, this.height);
  final int width;
  final int height;
}

enum StoryMetric {
  title, date, duration, exercises, sets, repetitions, volumeKg,
  recordCount, records, workoutCount, weeklyTarget, badgeTier, teamSize,
}

typedef StoryRecord = ({
  String exercise,
  double liftedKg,
  int? repetitions,
});

typedef StoryPrivacy = ({bool profilePhoto, bool gymName});

class StoryOptions {
  StoryOptions({
    required this.theme,
    this.template = StoryTemplate.minimal,
    this.format = StoryFormat.story,
    this.privacy = (profilePhoto: false, gymName: false),
    Set<StoryMetric>? metrics,
  }) : metrics = Set.unmodifiable(metrics ?? StoryMetric.values.toSet());

  final AppThemeType theme;
  final StoryTemplate template;
  final StoryFormat format;
  final StoryPrivacy privacy;
  final Set<StoryMetric> metrics;
}

/// Safe renderer input. No account IDs, source IDs, private workout fields,
/// member identities, or unselected metrics are passed to PNG encoders.
class StoryContent {
  StoryContent({
    required this.kind,
    required this.options,
    required Map<StoryMetric, Object> metrics,
    this.photo,
    this.gymName,
  }) : metrics = Map.unmodifiable(metrics);

  final StoryKind kind;
  final StoryOptions options;
  final Map<StoryMetric, Object> metrics;
  final String? photo;
  final String? gymName;

  String get brand => const AppStrings().appName;
  // Existing AnimatedSplashLogo glyph.
  IconData get logo => Icons.bolt_rounded;
  AppThemePalette get palette => AppTheme.getPalette(options.theme);
}

class GymStory {
  const GymStory({
    required this.sourceId,
    required this.userId,
    required this.createdAt,
    required this.content,
  });

  final String sourceId;
  final String userId;
  final DateTime createdAt;
  final StoryContent content;
}

typedef StoryRequest = ({StoryKind kind, String id, String? recordId});

enum StoryFailure implements Exception {
  expired, unavailable, invalidSource, emptySelection, stalePreview,
  pngUnsupported, sharingUnsupported, invalidPng, exportFailed,
}
