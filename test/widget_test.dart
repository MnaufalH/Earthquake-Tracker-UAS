import 'package:earthquaketracker/models/earthquake_stats.dart';
import 'package:earthquaketracker/widgets/bucket_bar_list.dart';
import 'package:earthquaketracker/widgets/timeline_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BucketBarList menampilkan label dan jumlah', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: BucketBarList(buckets: [
          StatBucket(label: 'Dangkal', caption: '< 70 km', count: 3),
          StatBucket(label: 'Dalam', caption: '> 300 km', count: 1),
        ]),
      ),
    ));
    expect(find.text('Dangkal'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Dalam'), findsOneWidget);
  });

  testWidgets('TimelineChart menampilkan label awal dan akhir', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: TimelineChart(slots: [
          TimeSlot('01/12', 2),
          TimeSlot('02/12', 5),
          TimeSlot('03/12', 1),
        ]),
      ),
    ));
    expect(find.text('01/12'), findsOneWidget);
    expect(find.text('03/12'), findsOneWidget);
  });
}
