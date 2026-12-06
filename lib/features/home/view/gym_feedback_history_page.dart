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

  final _selectedStatus = ValueNotifier<GymFeedbackStatus?>(null);
  final _feedbackEntries = ValueNotifier<List<GymFeedback>>(const []);
  final _entriesByStatus = <GymFeedbackStatus, List<GymFeedback>>{};
  int _resolvedCount = 0;
  int _openCount = 0;

  @override
  void initState() {
    super.initState();

    _loadAccount();
    _feedbackController.addListener(_refreshFeedback);
  }

  @override
  void didUpdateWidget(covariant GymFeedbackHistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gymId != widget.gymId ||
        oldWidget.memberId != widget.memberId) {
      _loadAccount();
    }
  }

  @override
  void dispose() {
    _feedbackController.removeListener(_refreshFeedback);
    _feedbackEntries.dispose();
    _selectedStatus.dispose();
    super.dispose();
  }

  void _loadAccount() {
    _feedbackController.initialize(
      gymId: widget.gymId,
      memberId: widget.memberId,
    );
    _refreshFeedback();
  }

  void _refreshFeedback() {
    final entries = _feedbackController.getFeedbackEntries(
      gymId: widget.gymId,
      memberId: widget.memberId,
    );
    if (identical(entries, _feedbackEntries.value)) return;

    _entriesByStatus.clear();
    _resolvedCount = 0;
    _openCount = 0;
    for (final entry in entries) {
      (_entriesByStatus[entry.status] ??= []).add(entry);
      if (entry.status == GymFeedbackStatus.resolved) _resolvedCount++;
      if (entry.status == GymFeedbackStatus.pending ||
          entry.status == GymFeedbackStatus.inReview) {
        _openCount++;
      }
    }
    _feedbackEntries.value = entries;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.feedbackHistory)),
      body: SafeArea(
        child: ValueListenableBuilder<List<GymFeedback>>(
          valueListenable: _feedbackEntries,
          builder: (context, feedbackEntries, child) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildSummary(feedbackEntries.length),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<GymFeedbackStatus?>(
                    valueListenable: _selectedStatus,
                    builder: (context, status, child) => _buildFilters(status),
                  ),
                ),
                ValueListenableBuilder<GymFeedbackStatus?>(
                  valueListenable: _selectedStatus,
                  builder: (context, status, child) {
                    final entries = status == null
                        ? feedbackEntries
                        : _entriesByStatus[status] ?? const <GymFeedback>[];
                    if (entries.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmptyState(feedbackEntries.isEmpty),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: _buildFeedbackList(entries),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Bildirim özeti

  Widget _buildSummary(int totalCount) {
    final theme = Theme.of(context);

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
                  value: totalCount,
                  color: theme.colorScheme.primary,
                ),
              ),
              Expanded(
                child: _FeedbackSummaryItem(
                  title: _strings.feedbackResolved,
                  value: _resolvedCount,
                  color: theme.brightness == Brightness.dark
                      ? Colors.lightGreen
                      : Colors.green.shade800,
                ),
              ),
              Expanded(
                child: _FeedbackSummaryItem(
                  title: _strings.openFeedbacks,
                  value: _openCount,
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

  Widget _buildFilters(GymFeedbackStatus? selectedStatus) {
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

          final bool isSelected = selectedStatus == status;

          return ChoiceChip(
            label: Text(status?.title ?? _strings.filterAll),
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
              _selectedStatus.value = status;
            },
          );
        },
      ),
    );
  }

  // Bildirim listesi

  Widget _buildFeedbackList(List<GymFeedback> feedbackEntries) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final GymFeedback feedback = feedbackEntries[index];

        return Padding(
          key: ValueKey(feedback.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: GymFeedbackItem(
            feedback: feedback,
            shouldShowDescription: true,
          ),
        );
      }, childCount: feedbackEntries.length),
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
