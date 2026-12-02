import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../prayer/methods.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final SettingsStore settings;

  static String _deg(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  String _angles(CalculationMethod m) {
    final ishaAngle = m.ishaAngle;
    final isha = ishaAngle != null ? 'Isha ${_deg(ishaAngle)}°' : 'Isha ${m.ishaMinutesAfterMaghrib} min after Maghrib';
    return 'Fajr ${_deg(m.fajrAngle)}°, $isha';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text('Asr time', style: theme.textTheme.titleSmall),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<AsrMethod>(
                segments: [
                  for (final a in AsrMethod.values) ButtonSegment(value: a, label: Text(a.label)),
                ],
                selected: {settings.asr},
                onSelectionChanged: (s) => settings.setAsr(s.first),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                "Hanafi Asr starts when a shadow is twice an object's height; the standard rule uses once its height.",
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Calculation method', style: theme.textTheme.titleSmall),
            ),
            for (final m in CalculationMethod.values)
              ListTile(
                title: Text(m.label),
                subtitle: Text(_angles(m)),
                trailing: m == settings.method ? Icon(Icons.check, color: theme.colorScheme.primary) : null,
                selected: m == settings.method,
                onTap: () => settings.setMethod(m),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Most of Pakistan follows the University of Islamic Sciences, Karachi with Hanafi Asr.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
