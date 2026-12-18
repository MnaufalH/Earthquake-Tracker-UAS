import 'package:flutter/material.dart';

import '../models/earthquake_stats.dart';

/// Diagram batang vertikal sederhana (tanpa package grafik tambahan).
class TimelineChart extends StatelessWidget {
  final List<TimeSlot> slots;

  const TimelineChart({super.key, required this.slots});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var maxCount = 0;
    for (final s in slots) {
      if (s.count > maxCount) maxCount = s.count;
    }
    final mid = slots[slots.length ~/ 2].label;

    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text('Puncak: $maxCount gempa/slot',
              style: theme.textTheme.bodySmall),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in slots)
                Expanded(
                  child: Tooltip(
                    message: '${s.label}: ${s.count} gempa',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: maxCount == 0
                              ? 0.02
                              : (s.count / maxCount).clamp(0.02, 1.0),
                          widthFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(slots.first.label, style: theme.textTheme.bodySmall),
            Text(mid, style: theme.textTheme.bodySmall),
            Text(slots.last.label, style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
