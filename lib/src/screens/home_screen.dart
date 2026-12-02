import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/cities.dart';
import '../data/settings_store.dart';
import '../format.dart';
import '../prayer/methods.dart';
import '../prayer/prayer_times.dart';
import '../widgets/qibla_compass.dart';
import 'city_picker.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings, required this.clock});

  final SettingsStore settings;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;

  /// Days away from today in Pakistan (0 = today).
  int _dayOffset = 0;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_dayOffset == 0) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  DateTime get _nowUtc => widget.clock().toUtc();

  /// Today's date as it reads on a wall clock in Pakistan.
  DateTime get _todayLocal {
    final local = _nowUtc.add(pakistanUtcOffset);
    return DateTime(local.year, local.month, local.day);
  }

  PrayerTimes _timesFor(DateTime day) {
    final s = widget.settings;
    return PrayerTimes.calculate(
      date: day,
      latitude: s.city.latitude,
      longitude: s.city.longitude,
      utcOffset: pakistanUtcOffset,
      method: s.method,
      asr: s.asr,
    );
  }

  Future<void> _pickCity() async {
    final city = await showCityPicker(context, selected: widget.settings.city);
    if (city != null) await widget.settings.setCity(city);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, child) {
        final theme = Theme.of(context);
        final settings = widget.settings;
        final day = _todayLocal.add(Duration(days: _dayOffset));
        final times = _timesFor(day);
        final isToday = _dayOffset == 0;
        final now = _nowUtc;

        Prayer? next;
        DateTime? nextAt;
        if (isToday) {
          next = times.nextAfter(now);
          if (next != null) {
            nextAt = times[next];
          } else {
            next = Prayer.fajr;
            nextAt = _timesFor(day.add(const Duration(days: 1))).fajr;
          }
        }
        final bearing = qiblaBearing(settings.city.latitude, settings.city.longitude);

        return Scaffold(
          appBar: AppBar(
            title: InkWell(
              onTap: _pickCity,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.place_outlined, size: 20),
                    const SizedBox(width: 6),
                    Text(settings.city.name),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.tune),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (context) => SettingsScreen(settings: settings)),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous day',
                    onPressed: () => setState(() => _dayOffset--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(formatLongDate(day), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                  ),
                  IconButton(
                    tooltip: 'Next day',
                    onPressed: () => setState(() => _dayOffset++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              if (!isToday)
                Center(
                  child: TextButton(onPressed: () => setState(() => _dayOffset = 0), child: const Text('Back to today')),
                ),
              if (next != null && nextAt != null) ...[
                const SizedBox(height: 8),
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text('Next: ${next.label}', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          formatCountdown(nextAt.difference(now)),
                          key: const ValueKey('countdown'),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text('at ${formatTime(nextAt.add(pakistanUtcOffset))}'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final p in Prayer.values)
                      _PrayerRow(
                        prayer: p,
                        time: formatTime(times.local(p)),
                        highlighted: isToday && p == next && nextAt == times[p],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      QiblaCompass(bearing: bearing),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Qibla', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              '${bearing.toStringAsFixed(1)}° from true north, ${compassPoint(bearing)}',
                              key: const ValueKey('qibla'),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Hold the phone flat with its top pointing north, then face the arrow.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${settings.method.label}, ${settings.asr.label} Asr. Local mosques may add a few minutes for caution.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.prayer, required this.time, required this.highlighted});

  final Prayer prayer;
  final String time;
  final bool highlighted;

  static const _icons = {
    Prayer.fajr: Icons.dark_mode_outlined,
    Prayer.sunrise: Icons.wb_twilight,
    Prayer.dhuhr: Icons.wb_sunny_outlined,
    Prayer.asr: Icons.light_mode_outlined,
    Prayer.maghrib: Icons.nights_stay_outlined,
    Prayer.isha: Icons.bedtime_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = !prayer.isPrayer;
    final style = highlighted
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)
        : theme.textTheme.titleMedium?.copyWith(color: muted ? theme.colorScheme.onSurfaceVariant : null);
    return ListTile(
      leading: Icon(_icons[prayer], color: highlighted ? theme.colorScheme.primary : null),
      title: Text(prayer.label, style: style),
      trailing: Text(time, key: ValueKey('time-${prayer.name}'), style: style),
      selected: highlighted,
    );
  }
}
