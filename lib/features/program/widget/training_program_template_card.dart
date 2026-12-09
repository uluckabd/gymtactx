import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/model/training_program_template.dart';
import 'package:gymtactx/product/constants/program_card_colors.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingProgramTemplateCard extends StatelessWidget {
  const TrainingProgramTemplateCard({
    super.key,
    required this.template,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  static const _strings = AppStrings();

  static const double _width = 164;
  static const double _padding = 16;

  final TrainingProgramTemplate template;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: _width,
      child: Card(
        color: ProgramCardColors.background(context, accentColor),
        shape: ProgramCardColors.shape(accentColor),
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 32, color: accentColor),

                const SizedBox(height: 12),

                Text(
                  template.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 6),

                Text(
                  template.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),

                const Spacer(),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _strings.inspectTrainingProgram,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 16, color: accentColor),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
