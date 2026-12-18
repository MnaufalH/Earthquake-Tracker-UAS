import 'package:flutter/material.dart';

import '../models/earthquake_stats.dart';
import '../services/usgservices.dart';
import '../utils/filter_options.dart';
import '../utils/magnitude_utils.dart';
import '../widgets/bucket_bar_list.dart';
import '../widgets/earthquake_tile.dart';
import '../widgets/message_view.dart';
import '../widgets/timeline_chart.dart';
import 'detail_screen.dart';

/// Halaman baru (UAS): statistik dan analisis gempa.
///
/// Dibuka dari HomeScreen dengan membawa filter yang sedang aktif, lalu
/// mengambil data dari USGS dan mengolahnya menjadi ringkasan, distribusi,
/// grafik waktu, wilayah teratas, dan gempa terkuat.
class StatistikScreen extends StatefulWidget {
  final int periodIndex;
  final int magIndex;
  final bool indonesiaOnly;

  const StatistikScreen({
    super.key,
    this.periodIndex = 2,
    this.magIndex = 2,
    this.indonesiaOnly = false,
  });

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
  final UsgsService _service = UsgsService();

  late int _periodIndex;
  late int _magIndex;
  late bool _indonesiaOnly;
  late Future<StatsResult> _future;

  @override
  void initState() {
    super.initState();
    _periodIndex = widget.periodIndex;
    _magIndex = widget.magIndex;
    _indonesiaOnly = widget.indonesiaOnly;
    _future = _fetch();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<StatsResult> _fetch() => _service.fetchStatistics(
        period: kPeriods[_periodIndex].duration,
        minMagnitude: kMagnitudes[_magIndex].value,
        indonesiaOnly: _indonesiaOnly,
      );

  void _reload() {
    setState(() {
      _future = _fetch();
    });
  }

  Future<void> _refresh() async {
    final newFuture = _fetch();
    setState(() {
      _future = newFuture;
    });
    try {
      await newFuture;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Gempa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
            onPressed: _reload,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: FutureBuilder<StatsResult>(
              future: _future,
              builder: (context, snapshot) {
                // 1) LOADING
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Menghitung statistik gempa...'),
                      ],
                    ),
                  );
                }

                // 2) ERROR
                if (snapshot.hasError) {
                  final err = snapshot.error;
                  final msg = err is ApiException
                      ? err.message
                      : 'Terjadi kesalahan yang tidak terduga.';
                  return MessageView(
                    icon: Icons.error_outline,
                    message: msg,
                    buttonLabel: 'Coba lagi',
                    onPressed: _reload,
                  );
                }

                // 3) SUCCESS (atau data kosong)
                final result = snapshot.data!;
                final stats = result.stats;
                if (stats == null) {
                  return MessageView(
                    icon: Icons.search_off,
                    message: 'Tidak ada gempa yang sesuai dengan filter.',
                    buttonLabel: 'Muat ulang',
                    onPressed: _reload,
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: _StatsView(
                    stats: stats,
                    truncated: result.truncated,
                    indonesiaOnly: _indonesiaOnly,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < kPeriods.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kPeriods[i].label),
                      selected: _periodIndex == i,
                      onSelected: (_) {
                        _periodIndex = i;
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < kMagnitudes.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kMagnitudes[i].label),
                      selected: _magIndex == i,
                      onSelected: (_) {
                        _magIndex = i;
                        _reload();
                      },
                    ),
                  ),
                FilterChip(
                  avatar: const Icon(Icons.flag, size: 18),
                  label: const Text('Indonesia'),
                  selected: _indonesiaOnly,
                  onSelected: (value) {
                    _indonesiaOnly = value;
                    _reload();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Isi halaman saat data berhasil diperoleh.
class _StatsView extends StatelessWidget {
  final EarthquakeStats stats;
  final bool truncated;
  final bool indonesiaOnly;

  const _StatsView({
    required this.stats,
    required this.truncated,
    required this.indonesiaOnly,
  });

  @override
  Widget build(BuildContext context) {
    final strongestInfo = magnitudeInfo(stats.strongest.magnitude);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        if (truncated)
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Data dibatasi ${UsgsService.statsLimit} gempa terbaru. '
                      'Persempit filter agar statistik mencakup seluruh periode.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        _Section(
          title: 'Ringkasan',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatTile(
                icon: Icons.list_alt,
                label: 'Total gempa',
                value: '${stats.total}',
              ),
              _StatTile(
                icon: Icons.bolt,
                label: 'Terkuat (${strongestInfo.label})',
                value: 'M ${stats.strongest.magnitude.toStringAsFixed(1)}',
                color: strongestInfo.color,
              ),
              _StatTile(
                icon: Icons.speed,
                label: 'Rata-rata magnitudo',
                value: 'M ${stats.averageMagnitude.toStringAsFixed(2)}',
              ),
              _StatTile(
                icon: Icons.vertical_align_bottom,
                label: 'Rata-rata kedalaman',
                value: '${stats.averageDepthKm.toStringAsFixed(0)} km',
              ),
              _StatTile(
                icon: Icons.waves,
                label: 'Peringatan tsunami',
                value: '${stats.tsunamiCount}',
                color: stats.tsunamiCount > 0 ? Colors.blue : null,
              ),
            ],
          ),
        ),
        _Section(
          title: 'Distribusi magnitudo',
          child: BucketBarList(buckets: stats.magnitudeBuckets),
        ),
        _Section(
          title: 'Distribusi kedalaman',
          child: BucketBarList(buckets: stats.depthBuckets),
        ),
        if (stats.timeline.length >= 3)
          _Section(
            title: stats.timelineIsHourly
                ? 'Frekuensi per jam'
                : 'Frekuensi per hari',
            child: TimelineChart(slots: stats.timeline),
          ),
        _Section(
          title: indonesiaOnly
              ? 'Lokasi terdekat teratas'
              : 'Wilayah dengan gempa terbanyak',
          child: BucketBarList(buckets: stats.topRegions),
        ),
        _Section(
          title: '5 gempa terkuat',
          padded: false,
          child: Column(
            children: [
              for (final quake in stats.topStrongest)
                EarthquakeTile(
                  key: ValueKey(quake.id),
                  quake: quake,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(quake: quake),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final bool padded;

  const _Section({
    required this.title,
    required this.child,
    this.padded = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: padded
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: padded
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: accent),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
