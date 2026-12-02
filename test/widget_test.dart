import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salah_times/src/app.dart';
import 'package:salah_times/src/data/cities.dart';
import 'package:salah_times/src/data/settings_store.dart';

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows times, the next prayer and the qibla for the chosen city', (tester) async {
    useTallScreen(tester);
    final settings = SettingsStore();
    await settings.setCity(cities.firstWhere((c) => c.name == 'Lahore'));
    // 10:00 in Pakistan on 20 Oct 2026
    final now = DateTime.utc(2026, 10, 20, 5, 0);

    await tester.pumpWidget(SalahApp(settings: settings, clock: () => now));

    expect(find.text('Lahore'), findsOneWidget);
    expect(find.text('Tuesday, 20 October 2026'), findsOneWidget);
    expect(find.text('Next: Dhuhr'), findsOneWidget);
    final dhuhr = tester.widget<Text>(find.byKey(const ValueKey('time-dhuhr')));
    expect(dhuhr.data, anyOf('11:46 AM', '11:47 AM', '11:48 AM'));
    expect(find.textContaining('from true north'), findsOneWidget);

    await tester.tap(find.byTooltip('Next day'));
    await tester.pump();
    expect(find.text('Wednesday, 21 October 2026'), findsOneWidget);
    expect(find.text('Back to today'), findsOneWidget);
    expect(find.textContaining('Next:'), findsNothing);
  });

  testWidgets('changing the Asr method updates the times', (tester) async {
    useTallScreen(tester);
    final settings = SettingsStore();
    final now = DateTime.utc(2026, 12, 3, 5, 0);
    await tester.pumpWidget(SalahApp(settings: settings, clock: () => now));
    final before = tester.widget<Text>(find.byKey(const ValueKey('time-asr'))).data;

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final after = tester.widget<Text>(find.byKey(const ValueKey('time-asr'))).data;
    expect(after, isNot(before));
  });
}
