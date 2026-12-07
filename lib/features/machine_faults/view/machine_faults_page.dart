import 'package:flutter/material.dart';
import 'package:gymtactx/features/machine_faults/data/machine_fault_mock_data.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';
import 'package:gymtactx/features/machine_faults/widget/machine_fault_card.dart';
import 'package:gymtactx/features/machine_faults/widget/machine_fault_filter.dart';
import 'package:gymtactx/features/machine_faults/widget/machine_fault_summary.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MachineFaultsPage extends StatefulWidget {
  const MachineFaultsPage({super.key, required this.gymId});

  final String gymId;

  @override
  State<MachineFaultsPage> createState() => _MachineFaultsPageState();
}

class _MachineFaultsPageState extends State<MachineFaultsPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  late List<MachineFault> _faults;

  final _selectedStatus = ValueNotifier<MachineFaultStatus>(
    MachineFaultStatus.reported,
  );

  @override
  void initState() {
    super.initState();

    _loadMockData();
  }

  void _loadMockData() {
    _faults = MachineFaultMockData.getFaults(widget.gymId);
  }

  @override
  void didUpdateWidget(covariant MachineFaultsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.gymId != widget.gymId) {
      _loadMockData();
      _selectedStatus.value = MachineFaultStatus.reported;
    }
  }

  int _countFaults(MachineFaultStatus status) {
    return _faults.where((fault) => fault.status == status).length;
  }

  List<MachineFault> _filterFaults(MachineFaultStatus status) {
    return _faults.where((fault) => fault.status == status).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.machineFaultsTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            children: [
              FadeSlideAnimation(child: _buildSummary()),

              const SizedBox(height: _spacing),

              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval,
                child: _buildFilter(),
              ),

              const SizedBox(height: _spacing),

              Expanded(child: _buildFaultList()),
            ],
          ),
        ),
      ),
    );
  }

  // Arıza durumlarının özeti

  Widget _buildSummary() {
    return MachineFaultSummary(
      reportedCount: _countFaults(MachineFaultStatus.reported),
      maintenanceCount: _countFaults(MachineFaultStatus.underMaintenance),
      resolvedCount: _countFaults(MachineFaultStatus.resolved),
    );
  }

  // Durum filtresi

  Widget _buildFilter() {
    return ValueListenableBuilder<MachineFaultStatus>(
      valueListenable: _selectedStatus,
      builder: (context, status, child) {
        return MachineFaultFilter(
          selectedStatus: status,
          onChanged: (value) {
            _selectedStatus.value = value;
          },
        );
      },
    );
  }

  // Arıza listesi

  Widget _buildFaultList() {
    return ValueListenableBuilder<MachineFaultStatus>(
      valueListenable: _selectedStatus,
      builder: (context, status, child) {
        final faults = _filterFaults(status);

        if (faults.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.separated(
          key: ValueKey(status),
          itemCount: faults.length,
          separatorBuilder: (context, index) {
            return const SizedBox(height: _spacing);
          },
          itemBuilder: (context, index) {
            final fault = faults[index];

            final animationIndex = index > 3 ? 3 : index;

            return FadeSlideAnimation(
              key: ValueKey(fault.id),
              delay: AppAnimationDuration.staggerInterval * animationIndex,
              child: MachineFaultCard(fault: fault),
            );
          },
        );
      },
    );
  }

  // Arıza bulunmadığında

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.build_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: 12),

          Text(
            _strings.machineFaultEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _selectedStatus.dispose();

    super.dispose();
  }
}
