import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:hiitbox/format.dart';
import 'package:hiitbox/models/workout_step.dart';

/// Alle stappen, met de huidige bovenaan. De lijst schuift vanzelf mee.
class StepList extends StatefulWidget {
  final List<WorkoutStep> steps;
  final int current;
  final bool showMinutes;

  const StepList({
    super.key,
    required this.steps,
    required this.current,
    required this.showMinutes,
  });

  @override
  State<StepList> createState() => _StepListState();
}

class _StepListState extends State<StepList> {
  static const _rowHeight = 76.0;

  late final _scroll =
      ScrollController(initialScrollOffset: widget.current * _rowHeight);

  @override
  void didUpdateWidget(StepList old) {
    super.didUpdateWidget(old);
    if (old.current == widget.current) return;
    _scroll.animateTo(
      widget.current * _rowHeight,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView.builder(
        controller: _scroll,
        // Lege ruimte onderaan, zodat ook de laatste stap bovenaan raakt.
        padding:
            EdgeInsets.only(bottom: max(0, constraints.maxHeight - _rowHeight)),
        itemExtent: _rowHeight,
        itemCount: widget.steps.length,
        itemBuilder: (context, index) => _StepRow(
          step: widget.steps[index],
          active: index == widget.current,
          showMinutes: widget.showMinutes,
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final WorkoutStep step;
  final bool active;
  final bool showMinutes;

  const _StepRow({
    required this.step,
    required this.active,
    required this.showMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: active ? Colors.white : Colors.white60,
      fontSize: active ? 32 : 26,
      fontWeight: active ? FontWeight.bold : null,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white24, width: 3)),
      ),
      child: Row(
        children: [
          SizedBox(width: 48, child: _text(_number, style)),
          Expanded(child: _text(step.title, style, maxLines: 2)),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: _text(
                formatDuration(step.seconds, showMinutes: showMinutes), style,
                align: TextAlign.end),
          ),
        ],
      ),
    );
  }

  /// Enkel stappen die meetellen, krijgen een nummer.
  String get _number => step.progress.isEmpty ? '' : '${step.index + 1}';

  Widget _text(String text, TextStyle style,
          {int maxLines = 1, TextAlign? align}) =>
      AutoSizeText(
        text,
        maxLines: maxLines,
        minFontSize: 14,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: style,
      );
}
