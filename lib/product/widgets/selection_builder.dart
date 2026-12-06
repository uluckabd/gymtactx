import 'package:flutter/widgets.dart';

class SelectionBuilder<T> extends StatefulWidget {
  const SelectionBuilder({
    super.key,
    required this.listenable,
    required this.select,
    required this.builder,
  });

  final Listenable listenable;
  final T Function() select;
  final Widget Function(BuildContext context, T selection) builder;

  @override
  State<SelectionBuilder<T>> createState() => _SelectionBuilderState<T>();
}

class _SelectionBuilderState<T> extends State<SelectionBuilder<T>> {
  late T _selection;

  @override
  void initState() {
    super.initState();
    _selection = widget.select();
    widget.listenable.addListener(_handleChange);
  }

  @override
  void didUpdateWidget(covariant SelectionBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_handleChange);
      widget.listenable.addListener(_handleChange);
    }
    _selection = widget.select();
  }

  void _handleChange() {
    if (!mounted) return;
    final next = widget.select();
    if (next == _selection) return;
    setState(() => _selection = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _selection);

  @override
  void dispose() {
    widget.listenable.removeListener(_handleChange);
    super.dispose();
  }
}
