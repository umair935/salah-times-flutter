import 'package:flutter_test/flutter_test.dart';
import 'package:salah_times/src/data/cities.dart';
import 'package:salah_times/src/format.dart';
import 'package:salah_times/src/prayer/methods.dart';
import 'package:salah_times/src/prayer/prayer_times.dart';

City city(String name) => cities.firstWhere((c) => c.name == name);

PrayerTimes timesFor(String cityName, DateTime date, {CalculationMethod method = CalculationMethod.karachi, AsrMethod asr = AsrMethod.hanafi}) {
  final c = city(cityName);
  return PrayerTimes.calculate(
    date: date,
    latitude: c.latitude,
    longitude: c.longitude,
    utcOffset: pakistanUtcOffset,
    method: method,
    asr: asr,
  );
}

/// Minutes past local midnight.
int minutesOf(PrayerTimes t, Prayer p) {
  final local = t.local(p);
  return local.hour * 60 + local.minute;
}

int hm(String s) {
  final parts = s.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

void expectWithinAMinute(PrayerTimes t, Map<Prayer, String> published) {
  published.forEach((p, value) {
    final diff = (minutesOf(t, p) - hm(value)).abs();
    expect(diff, lessThanOrEqualTo(1), reason: '${p.label}: got ${formatTime(t.local(p))}, published $value');
  });
}

void main() {
  group('matches published timetables', () {
    test('Lahore, 20 Oct 2026, Karachi method, Hanafi Asr', () {
      expectWithinAMinute(timesFor('Lahore', DateTime(2026, 10, 20)), {
        Prayer.fajr: '04:48',
        Prayer.sunrise: '06:09',
        Prayer.dhuhr: '11:47',
        Prayer.asr: '15:47',
        Prayer.maghrib: '17:25',
        Prayer.isha: '18:47',
      });
    });

    test('Lahore, 9 Nov 2026, Karachi method, Hanafi Asr', () {
      expectWithinAMinute(timesFor('Lahore', DateTime(2026, 11, 9)), {
        Prayer.fajr: '05:02',
        Prayer.sunrise: '06:25',
        Prayer.dhuhr: '11:47',
        Prayer.asr: '15:30',
        Prayer.maghrib: '17:08',
        Prayer.isha: '18:31',
      });
    });

    test('Lahore, 1 Dec 2026, Muslim World League, standard Asr', () {
      expectWithinAMinute(
        timesFor('Lahore', DateTime(2026, 12, 1), method: CalculationMethod.muslimWorldLeague, asr: AsrMethod.standard),
        {
          Prayer.fajr: '05:18',
          Prayer.sunrise: '06:44',
          Prayer.dhuhr: '11:52',
          Prayer.asr: '14:41',
          Prayer.maghrib: '17:00',
          Prayer.isha: '18:21',
        },
      );
    });
  });

  test('times are in order through the day, all year', () {
    for (var d = DateTime(2026, 1, 1); d.year == 2026; d = d.add(const Duration(days: 7))) {
      for (final name in ['Karachi', 'Lahore', 'Gilgit', 'Gwadar']) {
        final t = timesFor(name, d);
        final ordered = [for (final p in Prayer.values) t[p]];
        for (var i = 1; i < ordered.length; i++) {
          expect(ordered[i].isAfter(ordered[i - 1]), isTrue, reason: '$name ${d.toIso8601String()}');
        }
      }
    }
  });

  test('Hanafi Asr is later than standard Asr', () {
    final hanafi = timesFor('Faisalabad', DateTime(2026, 12, 3));
    final standard = timesFor('Faisalabad', DateTime(2026, 12, 3), asr: AsrMethod.standard);
    expect(hanafi.asr.isAfter(standard.asr), isTrue);
  });

  test('Umm al-Qura sets Isha 90 minutes after Maghrib', () {
    final t = timesFor('Karachi', DateTime(2026, 12, 3), method: CalculationMethod.ummAlQura);
    expect(t.isha.difference(t.maghrib).inMinutes, inInclusiveRange(89, 91));
  });

  group('next and current prayer', () {
    final t = timesFor('Lahore', DateTime(2026, 10, 20));

    test('mid morning: next is Dhuhr, current is Sunrise', () {
      final now = DateTime.utc(2026, 10, 20, 5, 0); // 10:00 in Pakistan
      expect(t.nextAfter(now), Prayer.dhuhr);
      expect(t.currentAt(now), Prayer.sunrise);
    });

    test('after Isha there is no next prayer today', () {
      final now = DateTime.utc(2026, 10, 20, 16, 0); // 21:00
      expect(t.nextAfter(now), isNull);
      expect(t.currentAt(now), Prayer.isha);
    });

    test('before Fajr nothing is current yet', () {
      expect(t.currentAt(DateTime.utc(2026, 10, 19, 22, 0)), isNull);
    });
  });

  group('qibla', () {
    test('bearings for Pakistani cities point west-southwest', () {
      expect(qiblaBearing(city('Lahore').latitude, city('Lahore').longitude), closeTo(260.4, 0.2));
      expect(qiblaBearing(city('Karachi').latitude, city('Karachi').longitude), closeTo(267.7, 0.2));
      expect(compassPoint(260.4), 'west');
      expect(compassPoint(250), 'west-southwest');
    });
  });

  group('formatting', () {
    test('formatTime', () {
      expect(formatTime(DateTime.utc(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(formatTime(DateTime.utc(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(formatTime(DateTime.utc(2026, 1, 1, 17, 4)), '5:04 PM');
    });

    test('formatCountdown', () {
      expect(formatCountdown(const Duration(hours: 1, minutes: 2, seconds: 5)), '1:02:05');
      expect(formatCountdown(const Duration(minutes: 9, seconds: 3)), '09:03');
      expect(formatCountdown(const Duration(seconds: -5)), '00:00');
    });

    test('formatLongDate', () {
      expect(formatLongDate(DateTime(2026, 12, 3)), 'Thursday, 3 December 2026');
    });
  });
}
