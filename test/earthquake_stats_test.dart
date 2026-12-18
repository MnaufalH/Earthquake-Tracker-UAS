import 'package:earthquaketracker/models/earthquake.dart';
import 'package:earthquaketracker/models/earthquake_stats.dart';
import 'package:flutter_test/flutter_test.dart';

Earthquake _q(String id, double mag, String place, DateTime time, double depth,
        {int tsunami = 0}) =>
    Earthquake(
      id: id,
      magnitude: mag,
      place: place,
      time: time,
      latitude: 0,
      longitude: 0,
      depthKm: depth,
      magType: 'mb',
      status: 'reviewed',
      tsunami: tsunami,
      significance: 1,
      url: '',
    );

void main() {
  final now = DateTime(2026, 12, 15, 10, 30);
  final data = [
    _q('1', 7.1, '10 km S of Tokyo, Japan', DateTime(2026, 12, 15, 9, 5), 30,
        tsunami: 1),
    _q('2', 4.6, '35 km SW of Pelabuhanratu, Indonesia',
        DateTime(2026, 12, 15, 9, 50), 80),
    _q('3', 1.5, 'Fiji region', DateTime(2026, 12, 14, 23, 0), 400),
    _q('4', 5.2, '5 km N of Tokyo, Japan', DateTime(2026, 12, 13, 1, 0), 10),
  ];

  group('EarthquakeStats', () {
    test('menghitung ringkasan', () {
      final s = EarthquakeStats.fromQuakes(data,
          period: const Duration(days: 7), now: now);
      expect(s.total, 4);
      expect(s.strongest.id, '1');
      expect(s.averageMagnitude, closeTo(4.6, 1e-9));
      expect(s.tsunamiCount, 1);
    });

    test('distribusi magnitudo dan kedalaman', () {
      final s = EarthquakeStats.fromQuakes(data,
          period: const Duration(days: 7), now: now);
      expect(s.magnitudeBuckets.map((b) => b.count), [1, 0, 1, 1, 0, 1]);
      expect(s.depthBuckets.map((b) => b.count), [2, 1, 1]);
    });

    test('wilayah teratas dan lokasi terdekat', () {
      final s = EarthquakeStats.fromQuakes(data,
          period: const Duration(days: 7), now: now);
      expect(s.topRegions.first.label, 'Japan');
      expect(s.topRegions.first.count, 2);
      expect(
        EarthquakeStats.regionOf('35 km SW of Pelabuhanratu, Indonesia',
            byNearestPlace: true),
        'Pelabuhanratu',
      );
    });

    test('timeline harian mencakup semua gempa', () {
      final s = EarthquakeStats.fromQuakes(data,
          period: const Duration(days: 7), now: now);
      expect(s.timelineIsHourly, isFalse);
      expect(s.timeline.length, 7);
      expect(s.timeline.last.count, 2);
      expect(s.timeline.fold<int>(0, (a, b) => a + b.count), 4);
    });

    test('timeline per jam untuk periode 24 jam', () {
      final s = EarthquakeStats.fromQuakes(data,
          period: const Duration(hours: 24), now: now);
      expect(s.timelineIsHourly, isTrue);
      expect(s.timeline.length, 24);
      expect(s.timeline.last.label, '10:00');
    });
  });
}
