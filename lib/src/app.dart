import 'package:material_ui/material_ui.dart';

import 'data/settings_store.dart';
import 'screens/home_screen.dart';

class SalahApp extends StatelessWidget {
  const SalahApp({super.key, required this.settings, this.clock});

  final SettingsStore settings;

  /// Injectable clock for tests; defaults to the real time.
  final DateTime Function()? clock;

  static const _seed = Color(0xFF0E7C66);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salah Times',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed), useMaterial3: true),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: HomeScreen(settings: settings, clock: clock ?? DateTime.now),
    );
  }
}
