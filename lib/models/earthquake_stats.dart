import 'earthquake.dart';

/// Satu kelompok pada distribusi (magnitudo, kedalaman, wilayah).
class StatBucket {
  final String label;
  final String? caption;

  /// Magnitudo acuan untuk menentukan warna batang (opsional).
  final double? representativeMag;
  final int count;

  const StatBucket({
    required this.label,
    required this.count,
    this.caption,
    this.representativeMag,
  });
}

/// Jumlah gempa pada satu slot waktu (per jam atau per hari).
class TimeSlot {
  final String label;
  final int count;
  const TimeSlot(this.label, this.count);
}

/// Hasil pengolahan daftar [Earthquake] menjadi statistik ringkas.
class EarthquakeStats {
  final int total;
  final Earthquake strongest;
  final double averageMagnitude;
  final double averageDepthKm;
  final int tsunamiCount;
  final List<StatBucket> magnitudeBuckets;
  final List<StatBucket> depthBuckets;
  final List<StatBucket> topRegions;
  final List<TimeSlot> timeline;
  final bool timelineIsHourly;
  final List<Earthquake> topStrongest;

  const EarthquakeStats({
    required this.total,
    required this.strongest,
    required this.averageMagnitude,
    required this.averageDepthKm,
    required this.tsunamiCount,
    required this.magnitudeBuckets,
    required this.depthBuckets,
    required this.topRegions,
    required this.timeline,
    required this.timelineIsHourly,
    required this.topStrongest,
  });

  /// Menghitung statistik. [quakes] tidak boleh kosong.
  ///
  /// [now] bisa diisi agar hasilnya dapat diuji secara deterministik.
  factory EarthquakeStats.fromQuakes(
    List<Earthquake> quakes, {
    required Duration period,
    bool groupByNearestPlace = false,
    DateTime? now,
  }) {
    assert(quakes.isNotEmpty, 'Daftar gempa tidak boleh kosong');

    var strongest = quakes.first;
    var magSum = 0.0;
    var depthSum = 0.0;
    var tsunami = 0;
    for (final q in quakes) {
      if (q.magnitude > strongest.magnitude) strongest = q;
      magSum += q.magnitude;
      depthSum += q.depthKm;
      if (q.tsunami == 1) tsunami++;
    }

    final sorted = [...quakes]
      ..sort((a, b) => b.magnitude.compareTo(a.magnitude));

    final hourly = period <= const Duration(hours: 24);
    return EarthquakeStats(
      total: quakes.length,
      strongest: strongest,
      averageMagnitude: magSum / quakes.length,
      averageDepthKm: depthSum / quakes.length,
      tsunamiCount: tsunami,
      magnitudeBuckets: _magnitudeBuckets(quakes),
      depthBuckets: _depthBuckets(quakes),
      topRegions: topRegionsOf(quakes, byNearestPlace: groupByNearestPlace),
      timeline: _timeline(quakes, period, now ?? DateTime.now(), hourly),
      timelineIsHourly: hourly,
      topStrongest: sorted.take(5).toList(),
    );
  }

  static List<StatBucket> _magnitudeBuckets(List<Earthquake> quakes) {
    // Batas sama dengan klasifikasi pada magnitudeInfo().
    const defs = [
      ('Sangat kecil', '< 2', 1.0, 0.0, 2.0),
      ('Kecil', '2 - 3,9', 3.0, 2.0, 4.0),
      ('Ringan', '4 - 4,9', 4.5, 4.0, 5.0),
      ('Sedang', '5 - 5,9', 5.5, 5.0, 6.0),
      ('Kuat', '6 - 6,9', 6.5, 6.0, 7.0),
      ('Sangat kuat', '≥ 7', 7.5, 7.0, 100.0),
    ];
    return [
      for (final d in defs)
        StatBucket(
          label: d.$1,
          caption: 'M ${d.$2}',
          representativeMag: d.$3,
          count: quakes
              .where((q) => q.magnitude >= d.$4 && q.magnitude < d.$5)
              .length,
        ),
    ];
  }

  static List<StatBucket> _depthBuckets(List<Earthquake> quakes) {
    int c(bool Function(double) test) =>
        quakes.where((q) => test(q.depthKm)).length;
    return [
      StatBucket(
          label: 'Dangkal',
          caption: '< 70 km',
          count: c((d) => d < 70)),
      StatBucket(
          label: 'Menengah',
          caption: '70 - 300 km',
          count: c((d) => d >= 70 && d <= 300)),
      StatBucket(
          label: 'Dalam',
          caption: '> 300 km',
          count: c((d) => d > 300)),
    ];
  }

  /// Nama wilayah dari teks USGS, mis. "27 km SSW of Tokyo, Japan" -> "Japan".
  /// Jika [byNearestPlace] true -> "Tokyo".
  static String regionOf(String place, {bool byNearestPlace = false}) {
    final p = place.trim();
    if (byNearestPlace) {
      final head = p.split(',').first;
      final idx = head.indexOf(' of ');
      return (idx >= 0 ? head.substring(idx + 4) : head).trim();
    }
    final comma = p.lastIndexOf(',');
    return (comma >= 0 ? p.substring(comma + 1) : p).trim();
  }

  static List<StatBucket> topRegionsOf(
    List<Earthquake> quakes, {
    bool byNearestPlace = false,
    int limit = 5,
  }) {
    final counts = <String, int>{};
    for (final q in quakes) {
      final key = regionOf(q.place, byNearestPlace: byNearestPlace);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return [
      for (final e in entries.take(limit))
        StatBucket(label: e.key, count: e.value),
    ];
  }

  static List<TimeSlot> _timeline(
    List<Earthquake> quakes,
    Duration period,
    DateTime now,
    bool hourly,
  ) {
    String two(int n) => n.toString().padLeft(2, '0');

    if (hourly) {
      final slots = period.inHours.clamp(1, 24);
      final endHour = DateTime(now.year, now.month, now.day, now.hour);
      final starts = [
        for (var i = slots - 1; i >= 0; i--)
          endHour.subtract(Duration(hours: i)),
      ];
      final counts = List<int>.filled(slots, 0);
      for (final q in quakes) {
        final h = DateTime(q.time.year, q.time.month, q.time.day, q.time.hour);
        final idx = starts.indexWhere((s) => s == h);
        if (idx >= 0) counts[idx]++;
      }
      return [
        for (var i = 0; i < slots; i++)
          TimeSlot('${two(starts[i].hour)}:00', counts[i]),
      ];
    }

    final days = period.inDays.clamp(1, 30);
    final today = DateTime(now.year, now.month, now.day);
    final starts = [
      for (var i = days - 1; i >= 0; i--) DateTime(today.year, today.month, today.day - i),
    ];
    final counts = List<int>.filled(days, 0);
    for (final q in quakes) {
      final d = DateTime(q.time.year, q.time.month, q.time.day);
      final idx = starts.indexWhere((s) => s == d);
      if (idx >= 0) counts[idx]++;
    }
    return [
      for (var i = 0; i < days; i++)
        TimeSlot('${two(starts[i].day)}/${two(starts[i].month)}', counts[i]),
    ];
  }
}
