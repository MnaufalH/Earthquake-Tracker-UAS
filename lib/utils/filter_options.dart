/// Opsi filter yang dipakai bersama oleh HomeScreen dan StatistikScreen.
class PeriodOption {
  final String label;
  final Duration duration;
  const PeriodOption(this.label, this.duration);
}

class MagOption {
  final String label;
  final double value;
  const MagOption(this.label, this.value);
}

const kPeriods = [
  PeriodOption('1 Jam', Duration(hours: 1)),
  PeriodOption('24 Jam', Duration(hours: 24)),
  PeriodOption('7 Hari', Duration(days: 7)),
  PeriodOption('30 Hari', Duration(days: 30)),
];

const kMagnitudes = [
  MagOption('Semua', 0),
  MagOption('M2.5+', 2.5),
  MagOption('M4.5+', 4.5),
  MagOption('M6+', 6),
];
