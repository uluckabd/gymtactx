import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProgramIcons {
  ProgramIcons._();

  static const Map<String, IconData> _icons = {
    'dumbbell': LucideIcons.dumbbell,
    'biceps-flexed': LucideIcons.bicepsFlexed,
    'heart-pulse': LucideIcons.heartPulse,
    'chart-no-axes-column-increasing': LucideIcons.chartNoAxesColumnIncreasing,
    'layers': LucideIcons.layers,
    'person-standing': LucideIcons.personStanding,
    'accessibility': LucideIcons.accessibility,
    'hand': LucideIcons.hand,
    'footprints': LucideIcons.footprints,
    'activity': LucideIcons.activity,
    'zap': LucideIcons.zap,
    'move': LucideIcons.move,
  };

  static IconData resolve(String iconKey) {
    return _icons[iconKey] ?? LucideIcons.dumbbell;
  }
}
