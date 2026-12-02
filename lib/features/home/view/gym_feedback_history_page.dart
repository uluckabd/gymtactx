import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/gym_feedback_controller.dart';
import '../model/gym_feedback.dart';
import '../widget/gym_feedback_item.dart';

class GymFeedbackHistoryPage extends StatefulWidget {
  const GymFeedbackHistoryPage({
    super.key,
    required this.gymId,
    required this.memberId,
  });

  final String gymId;
  final String memberId;

  @override
  State<GymFeedbackHistoryPage> createState() => _GymFeedbackHistoryPageState();
}

class _GymFeedbackHistoryPageState extends State<GymFeedbackHistoryPage> {
  final AppStrings _strings = const AppStrings();

  final GymFeedbackController _feedbackController =
      GymFeedbackController.instance;

  GymFeedbackStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();

    _feedbackController.initialize(
      gymId: widget.gymId,
      memberId: widget.memberId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.feedbackHistory)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _feedbackController,
          builder: (context, child) {
            final List<GymFeedback> feedbacks = _feedbackController
                .getFeedbacks(gymId: widget.gymId, memberId: widget.memberId);

            final List<GymFeedback> filteredFeedbacks = _filterFeedbacks(
              feedbacks,
            );

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildSummary(feedbacks),
                  ),
                ),
                SliverToBoxAdapter(child: _buildFilters()),

                if (filteredFeedbacks.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(feedbacks.isEmpty),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: _buildFeedbackList(filteredFeedbacks),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Bildirim özeti

  Widget _buildSummary(List<GymFeedback> feedbacks) {
    final theme = Theme.of(context);

    final int resolvedCount = feedbacks
        .where((feedback) => feedback.status == GymFeedbackStatus.resolved)
        .length;

    final int openCount = feedbacks
        .where(
          (feedback) =>
              feedback.status == GymFeedbackStatus.pending ||
              feedback.status == GymFeedbackStatus.inReview,
        )
        .length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 26,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _strings.feedbackHistory,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _FeedbackSummaryItem(
                  title: _strings.totalFeedbacks,
                  value: feedbacks.length,
                  color: theme.colorScheme.primary,
                ),
              ),
              Expanded(
                child: _FeedbackSummaryItem(
                  title: _strings.feedbackResolved,
                  value: resolvedCount,
                  color: theme.brightness == Brightness.dark
                      ? Colors.lightGreen
                      : Colors.green.shade800,
                ),
              ),
              Expanded(
                child: _FeedbackSummaryItem(
                  title: _strings.openFeedbacks,
                  value: openCount,
                  color: theme.brightness == Brightness.dark
                      ? Colors.amber
                      : Colors.orange.shade900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Durum filtreleri

  Widget _buildFilters() {
    final theme = Theme.of(context);

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: GymFeedbackStatus.values.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final GymFeedbackStatus? status = index == 0
              ? null
              : GymFeedbackStatus.values[index - 1];

          final bool isSelected = _selectedStatus == status;

          return ChoiceChip(
            label: Text(status?.title ?? _strings.allTime),
            selected: isSelected,
            showCheckmark: false,
            selectedColor: theme.colorScheme.primary,
            labelStyle: theme.textTheme.labelMedium?.copyWith(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              _selectStatus(status);
            },
          );
        },
      ),
    );
  }

  // Bildirim listesi

  Widget _buildFeedbackList(List<GymFeedback> feedbacks) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final GymFeedback feedback = feedbacks[index];

        return Padding(
          key: ValueKey(feedback.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: GymFeedbackItem(feedback: feedback, showDescription: true),
        );
      }, childCount: feedbacks.length),
    );
  }

  // Boş liste durumu

  Widget _buildEmptyState(bool hasNoFeedback) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              hasNoFeedback
                  ? _strings.noFeedback
                  : _strings.noFilteredFeedbacks,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Seçili duruma göre filtreleme

  List<GymFeedback> _filterFeedbacks(List<GymFeedback> feedbacks) {
    if (_selectedStatus == null) {
      return feedbacks;
    }

    return feedbacks.where((feedback) {
      return feedback.status == _selectedStatus;
    }).toList();
  }

  void _selectStatus(GymFeedbackStatus? status) {
    if (_selectedStatus == status) return;

    setState(() {
      _selectedStatus = status;
    });
  }
}

// Bildirim sayacı

class _FeedbackSummaryItem extends StatelessWidget {
  const _FeedbackSummaryItem({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          '$value',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
