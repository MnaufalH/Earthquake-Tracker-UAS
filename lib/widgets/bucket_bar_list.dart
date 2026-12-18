import 'package:flutter/material.dart';

import '../models/earthquake_stats.dart';
import '../utils/magnitude_utils.dart';

/// Daftar batang horizontal untuk menampilkan distribusi jumlah gempa.
class BucketBarList extends StatelessWidget {
  final List<StatBucket> buckets;

  const BucketBarList({super.key, required this.buckets});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var maxCount = 0;
    for (final b in buckets) {
      if (b.count > maxCount) maxCount = b.count;
    }

    return Column(
      children: [
        for (final b in buckets)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (b.caption != null)
                        Text(b.caption!, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: maxCount == 0 ? 0 : b.count / maxCount,
                      minHeight: 14,
                      color: b.representativeMag != null
                          ? magnitudeInfo(b.representativeMag!).color
                          : theme.colorScheme.primary,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '${b.count}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
