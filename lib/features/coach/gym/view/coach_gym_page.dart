import '../../../machine_intelligence/controller/machine_controller.dart';
import '../../../machine_intelligence/view/machine_detail_page.dart';
import '../../../machine_intelligence/widget/machine_widgets.dart' show pushMachine;
import 'package:flutter/material.dart';
import 'package:gymtactx/features/announcements/data/gym_announcement_mock_data.dart';
import 'package:gymtactx/features/announcements/widget/gym_announcement_card.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_dashboard_model.dart';
import 'package:gymtactx/features/coach/gym/widget/coach_gym_info_card.dart';
import 'package:gymtactx/features/explore/model/gym_announcement.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_inventory_summary.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_tile.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_image_viewer.dart';

class CoachGymPage extends StatefulWidget {
  const CoachGymPage({
    super.key,
    required this.gymId,
    required this.coachId,
    required this.loadDashboard,
    required this.machineRepository,
    this.intelligence,
  });

  final String gymId;
  final String coachId;
  final GymMachineRepository machineRepository;
  final MachineController? intelligence;

  final Future<CoachDashboardModel> Function(String gymId) loadDashboard;

  @override
  State<CoachGymPage> createState() => _CoachGymPageState();
}

class _CoachGymPageState extends State<CoachGymPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 20;
  static const int _previewMachineCount = 4;

  late List<GymAnnouncement> _announcements;
  late Future<CoachDashboardModel> _dashboardFuture;

  final _showAllMachines = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant CoachGymPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.gymId != widget.gymId ||
        oldWidget.coachId != widget.coachId) {
      _loadData();
      _showAllMachines.value = false;
    }
  }

  void _loadData() {
    _dashboardFuture = widget.loadDashboard(widget.gymId);

    _announcements = GymAnnouncementMockData.getAnnouncements(
      widget.gymId,
      widget.coachId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.coachGymManagementTitle)),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(_padding),
          children: [
            _buildAnimatedSection(index: 0, child: _buildGymInformation()),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(index: 1, child: _buildInventorySection()),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(
              index: 2,
              child: _buildAnnouncementsSection(),
            ),
          ],
        ),
      ),
    );
  }

  // Salon bilgileri

  Widget _buildGymInformation() {
    return FutureBuilder<CoachDashboardModel>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(_strings.gymInformationLoadError));
        }

        final dashboard = snapshot.data;

        if (dashboard == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return CoachGymInfoCard(
          gymName: dashboard.gymName,
          isOpen: dashboard.isOpen,
          workingHours: '07:00 – 23:00',
        );
      },
    );
  }

  // Makine envanteri

  Widget _buildInventorySection() {
    return ListenableBuilder(
      listenable: widget.machineRepository,
      builder: (context, child) {
        final machines = widget.machineRepository.gymId == widget.gymId
            ? widget.machineRepository.machines
            : const <GymMachine>[];
        return _buildInventory(machines);
      },
    );
  }

  Widget _buildInventory(List<GymMachine> machines) {
    final counts = List.filled(GymMachineStatus.values.length, 0);
    for (final machine in machines) {
      counts[machine.status.index]++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: _strings.gymInventoryTitle,
          action: _buildInventoryAction(machines.length),
        ),

        const SizedBox(height: 12),

        GymInventorySummary(
          activeCount: counts[GymMachineStatus.active.index],
          faultyCount: counts[GymMachineStatus.faulty.index],
          maintenanceCount: counts[GymMachineStatus.underMaintenance.index],
        ),

        const SizedBox(height: 12),

        _buildMachineList(machines),
      ],
    );
  }

  Widget _buildInventoryAction(int machineCount) {
    return ValueListenableBuilder<bool>(
      valueListenable: _showAllMachines,
      builder: (context, showAll, child) {
        return TextButton(
          onPressed: machineCount > _previewMachineCount
              ? () {
                  _showAllMachines.value = !showAll;
                }
              : null,
          child: Text(
            showAll && machineCount > _previewMachineCount
                ? _strings.gymInventoryShowLess
                : _strings.gymInventoryViewAll,
          ),
        );
      },
    );
  }

  Widget _buildMachineList(List<GymMachine> inventory) {
    return ValueListenableBuilder<bool>(
      valueListenable: _showAllMachines,
      builder: (context, showAll, child) {
        if (inventory.isEmpty) {
          return Center(child: Text(_strings.gymInventoryEmpty));
        }

        final machines = showAll
            ? inventory
            : inventory.take(_previewMachineCount).toList();

        return Card(
          child: Column(
            children: [
              for (int i = 0; i < machines.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),

                GymMachineTile(
                  key: ValueKey(machines[i].id),
                  machine: machines[i],
                  onTap: widget.intelligence == null ? null : () => pushMachine(
                    context, MachineDetailPage(widget.intelligence!, machines[i].id),
                  ),
                  onImageTap: () {
                    _openMachineImage(machines[i]);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // Ortak fotoğraf görüntüleyici

  void _openMachineImage(GymMachine machine) {
    AppImageViewer.show(
      context,
      title: machine.name,
      imageProvider: machine.hasImage ? NetworkImage(machine.imageUrl!) : null,
    );
  }

  // Duyurular

  Widget _buildAnnouncementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: _strings.announcementsTitle,
          action: TextButton.icon(
            onPressed: null,
            icon: const Icon(Icons.add_circle_outline),
            label: Text(_strings.announcementCreate),
          ),
        ),

        const SizedBox(height: 12),

        if (_announcements.isEmpty)
          Center(child: Text(_strings.announcementEmpty)),

        for (final announcement in _announcements) ...[
          GymAnnouncementCard(
            key: ValueKey(announcement.id),
            announcement: announcement,
            showStatus: true,
          ),

          const SizedBox(height: 12),
        ],
      ],
    );
  }

  // Bölüm başlığı

  Widget _buildSectionHeader({required String title, required Widget action}) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),

        action,
      ],
    );
  }

  // Ortak giriş animasyonu

  Widget _buildAnimatedSection({required int index, required Widget child}) {
    return FadeSlideAnimation(
      delay: AppAnimationDuration.staggerInterval * index,
      child: child,
    );
  }

  @override
  void dispose() {
    _showAllMachines.dispose();
    super.dispose();
  }
}
