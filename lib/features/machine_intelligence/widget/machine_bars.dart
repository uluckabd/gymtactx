import 'package:flutter/material.dart';
import 'machine_widgets.dart';

typedef MachineBar = (String, num?);

class MachineBars extends StatelessWidget {
  const MachineBars(this.title, this.data, {super.key, this.format, this.estimate = false});
  final String title;
  final List<MachineBar> data;
  final String Function(num)? format;
  final bool estimate;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final max = data.fold<double>(0, (n, entry) =>
        (entry.$2 ?? 0) > n ? entry.$2!.toDouble() : n);
    String value(num? n) => n == null ? mi.miUnknown : format?.call(n) ?? number(n);
    return MachinePanel(title, [
      if (!data.any((p) => p.$2 != null)) Text(mi.miMissing)
      else MachineChoice<int>(data.lastIndexWhere((p) => p.$2 != null), (selected, pick) {
        final index = selected.clamp(0, data.length - 1);
        return Column(children: [
          metric(data[index].$1, value(data[index].$2)),
          const SizedBox(height: 10),
          SizedBox(height: 134, child: ListView.builder(
            scrollDirection: Axis.horizontal, itemCount: data.length,
            itemExtent: 80,
            itemBuilder: (context, i) {
              final (label, amount) = data[i];
              final color = estimate ? scheme.tertiary : scheme.primary;
              return Semantics(
                selected: i == index, button: true, label: mi.miPair(label, value(amount)),
                child: InkWell(onTap: () => pick(i), child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(children: [
                    Expanded(child: Align(alignment: Alignment.bottomCenter,
                      child: amount == null ? Text(mi.miUnknown) : Container(
                        height: max == 0 ? 2 : 2 + 86 * amount / max, width: 22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: color.withValues(alpha: estimate ? 0.16 : i == index ? 1 : 0.55),
                          border: Border.all(color: color, width: i == index ? 2 : 1),
                        ),
                      ),
                    )),
                    const SizedBox(height: 6),
                    SizedBox(height: 30, child: Text(label, maxLines: 2,
                        textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall)),
                  ]),
                )),
              );
            },
          )),
        ]);
      }),
    ]);
  }
}
