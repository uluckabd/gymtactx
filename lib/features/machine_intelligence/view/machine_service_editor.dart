import 'package:flutter/material.dart';
import '../../auth/session/app_session.dart';
import '../controller/machine_controller.dart';
import '../model/machine_maintenance_record.dart';
import '../widget/machine_widgets.dart';

Future<DateTime?> pickServiceDate(BuildContext context, DateTime initial) async {
  final now = DateTime.now();
  final seed = initial.isBefore(now) ? now : initial.toLocal();
  final day = await showDatePicker(context: context,
      initialDate: seed, firstDate: now, lastDate: DateTime(seed.year + 10, 12, 31));
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(seed));
  if (time == null) return null;
  return DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

Future<void> editService(BuildContext context, MachineController controller, String machineId,
    {MachineMaintenanceRecord? record, bool complete = false}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context, isScrollControlled: true, useSafeArea: true,
    builder: (_) => _Editor(controller, machineId, record, complete),
  );
  if (saved == true && context.mounted && controller.active) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mi.miDone)));
  }
}

class _Editor extends StatefulWidget {
  const _Editor(this.controller, this.machineId, this.record, this.complete);
  final MachineController controller;
  final String machineId;
  final MachineMaintenanceRecord? record;
  final bool complete;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final error = ValueNotifier<String?>(null);
  final scheduled = ValueNotifier<DateTime>(DateTime.now().add(const Duration(days: 1)));
  final notes = TextEditingController();
  final parts = TextEditingController();
  final price = TextEditingController();
  final currency = TextEditingController();
  var type = MachineMaintenanceType.periodic;

  @override
  void initState() {
    super.initState();
    final old = widget.record;
    if (old != null) {
      notes.text = old.description ?? '';
      parts.text = old.replacedParts.join(', ');
      price.text = old.cost?.toString() ?? '';
      currency.text = old.currency ?? '';
    }
  }

  void submit() {
    final controller = widget.controller;
    if (!controller.active) return;
    final store = controller.store;
    final now = DateTime.now();
    final old = widget.record;
    final raw = price.text.trim();
    final cost = double.tryParse(raw.replaceAll(',', '.'));
    final code = currency.text.trim().toUpperCase();
    if ((raw.isNotEmpty && (cost == null || !cost.isFinite || cost < 0 ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(code))) ||
        (old?.cost != null && cost == null) ||
        (old == null && scheduled.value.isBefore(now))) {
      error.value = mi.miInvalid;
      return;
    }
    final list = parts.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final description = notes.text.trim();
    try {
      final bool ok;
      if (old == null) {
        ok = store.planMaintenance(MachineMaintenanceRecord(
          id: '${widget.machineId}_${now.microsecondsSinceEpoch}',
          machineId: widget.machineId, gymId: store.gymId, isDemo: store.isDemo,
          type: type, status: MachineMaintenanceStatus.scheduled,
          scheduledAt: scheduled.value, description: description,
          cost: cost, currency: cost == null ? null : code,
        ), asOf: now);
      } else if (widget.complete) {
        ok = store.completeMaintenance(old.id, asOf: now,
            performedBy: controller.faults.coachId, notes: description,
            parts: list, cost: cost, currency: cost == null ? null : code);
      } else {
        ok = store.updateMaintenanceDetails(old.id, asOf: now, notes: description,
            parts: list, cost: cost, currency: cost == null ? null : code);
      }
      if (ok) {
        Navigator.pop(context, true);
      } else {
        error.value = mi.saveFailed;
      }
    } on ArgumentError {
      error.value = mi.miInvalid;
    } on StateError {
      error.value = mi.miClosed;
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller.active
        ? Listenable.merge([widget.controller, AppSession.shared]) : AppSession.shared,
    builder: (context, _) {
      if (!widget.controller.active ||
          widget.controller.store.inventory.getMachine(widget.machineId) == null) {
        return SafeArea(child: Text(mi.miClosed));
      }
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.complete ? mi.miComplete : widget.record == null ? mi.miNew : mi.miEdit,
              style: Theme.of(context).textTheme.titleLarge),
          if (widget.record == null) ...[
            DropdownButtonFormField<MachineMaintenanceType>(
              value: type, isExpanded: true,
              decoration: InputDecoration(labelText: mi.miServiceType),
              items: [for (final value in MachineMaintenanceType.values)
                DropdownMenuItem(value: value, child: Text(mi.miTypes[value.index]))],
              onChanged: (v) => type = v ?? type,
            ),
            ValueListenableBuilder<DateTime>(valueListenable: scheduled,
              builder: (_, day, _) => OutlinedButton.icon(
                onPressed: () async {
                  final chosen = await pickServiceDate(context, day);
                  if (mounted && chosen != null) scheduled.value = chosen;
                }, icon: const Icon(Icons.calendar_today),
                label: Text(mi.miJoin([date(day), TimeOfDay.fromDateTime(day).format(context)])),
              )),
          ],
          TextField(controller: notes, maxLines: 3, decoration: InputDecoration(labelText: mi.miNotes)),
          if (widget.record != null)
            TextField(controller: parts, decoration: InputDecoration(labelText: mi.miParts,
                helperText: mi.miPartsHint, helperMaxLines: 2)),
          TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: mi.miPrice)),
          TextField(controller: currency, maxLength: 3, textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: mi.miCurrency, helperText: mi.miPriceHint, helperMaxLines: 2)),
          ValueListenableBuilder<String?>(valueListenable: error, builder: (_, text, _) =>
            text == null ? const SizedBox.shrink() :
                Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          if (widget.complete) Text(mi.miSafety),
          FilledButton(onPressed: submit, child: Text(widget.complete ? mi.miComplete : mi.save)),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(mi.cancel)),
        ]),
      );
    },
  );

  @override
  void dispose() {
    error.dispose(); scheduled.dispose(); notes.dispose(); parts.dispose();
    price.dispose(); currency.dispose();
    super.dispose();
  }
}
