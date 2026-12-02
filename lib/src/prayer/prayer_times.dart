import 'dart:math' as math;

import 'methods.dart';

/// Prayer times for one day and place, as UTC instants.
///
/// The astronomy follows the widely used PrayTimes algorithm: the sun's
/// declination and the equation of time are computed from the Julian date,
/// then each time is found as the moment the sun reaches a given angle.
class PrayerTimes {
  PrayerTimes._(this.date, this.utcOffset, this._times);

  /// The calendar day these times belong to (only year, month and day are used).
  final DateTime date;

  /// Offset of the place's local time from UTC, used for display.
  final Duration utcOffset;
  final Map<Prayer, DateTime> _times;

  DateTime operator [](Prayer p) => _times[p]!;

  DateTime get fajr => _times[Prayer.fajr]!;
  DateTime get sunrise => _times[Prayer.sunrise]!;
  DateTime get dhuhr => _times[Prayer.dhuhr]!;
  DateTime get asr => _times[Prayer.asr]!;
  DateTime get maghrib => _times[Prayer.maghrib]!;
  DateTime get isha => _times[Prayer.isha]!;

  /// The local wall-clock time of [p] as a UTC-based DateTime whose fields
  /// read as local time. Use its hour and minute for display.
  DateTime local(Prayer p) => _times[p]!.add(utcOffset);

  factory PrayerTimes.calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required Duration utcOffset,
    CalculationMethod method = CalculationMethod.karachi,
    AsrMethod asr = AsrMethod.hanafi,
    double elevationMeters = 0,
  }) {
    final jd = _julian(date.year, date.month, date.day) - longitude / (15 * 24);

    double midDay(double t) => _fixHour(12 - _sun(jd + t).equation);

    double sunAngleTime(double angle, double t, {bool beforeNoon = false}) {
      final decl = _sun(jd + t).declination;
      final noon = midDay(t);
      final cosT = (-_dsin(angle) - _dsin(decl) * _dsin(latitude)) / (_dcos(decl) * _dcos(latitude));
      // Clamp guards against tiny rounding errors pushing the value past +/-1
      final c = cosT < -1 ? -1.0 : (cosT > 1 ? 1.0 : cosT);
      final hours = _dacos(c) / 15;
      return beforeNoon ? noon - hours : noon + hours;
    }

    double asrTime(int factor, double t) {
      final decl = _sun(jd + t).declination;
      final angle = -_dacot(factor + _dtan((latitude - decl).abs()));
      return sunAngleTime(angle, t);
    }

    final horizon = 0.833 + 0.0347 * math.sqrt(elevationMeters < 0 ? 0 : elevationMeters);
    final hours = <Prayer, double>{
      Prayer.fajr: sunAngleTime(method.fajrAngle, 5 / 24, beforeNoon: true),
      Prayer.sunrise: sunAngleTime(horizon, 6 / 24, beforeNoon: true),
      Prayer.dhuhr: midDay(12 / 24),
      Prayer.asr: asrTime(asr.shadowFactor, 13 / 24),
      Prayer.maghrib: sunAngleTime(horizon, 18 / 24),
    };
    hours[Prayer.isha] = method.ishaMinutesAfterMaghrib != null
        ? hours[Prayer.maghrib]! + method.ishaMinutesAfterMaghrib! / 60
        : sunAngleTime(method.ishaAngle!, 18 / 24);

    final midnightUtc = DateTime.utc(date.year, date.month, date.day);
    final times = <Prayer, DateTime>{
      for (final e in hours.entries)
        // hours are mean solar time at the longitude; convert to UTC minutes
        e.key: midnightUtc.add(Duration(minutes: ((e.value - longitude / 15) * 60).round())),
    };
    return PrayerTimes._(DateTime(date.year, date.month, date.day), utcOffset, times);
  }

  /// The next prayer (Sunrise excluded) strictly after [now], or null if Isha has passed.
  Prayer? nextAfter(DateTime now) {
    for (final p in Prayer.values) {
      if (p.isPrayer && _times[p]!.isAfter(now)) return p;
    }
    return null;
  }

  /// The prayer whose time has started and not yet been followed by the next one.
  Prayer? currentAt(DateTime now) {
    Prayer? current;
    for (final p in Prayer.values) {
      if (!_times[p]!.isAfter(now)) current = p;
    }
    return current;
  }
}

class _SunPosition {
  const _SunPosition(this.declination, this.equation);

  final double declination;
  final double equation;
}

_SunPosition _sun(double jd) {
  final d = jd - 2451545.0;
  final g = _fixAngle(357.529 + 0.98560028 * d);
  final q = _fixAngle(280.459 + 0.98564736 * d);
  final l = _fixAngle(q + 1.915 * _dsin(g) + 0.020 * _dsin(2 * g));
  final e = 23.439 - 0.00000036 * d;
  final ra = _fixHour(_datan2(_dcos(e) * _dsin(l), _dcos(l)) / 15);
  return _SunPosition(_dasin(_dsin(e) * _dsin(l)), q / 15 - ra);
}

double _julian(int year, int month, int day) {
  var y = year;
  var m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + day + b - 1524.5;
}

const _deg = math.pi / 180;

double _dsin(double d) => math.sin(d * _deg);
double _dcos(double d) => math.cos(d * _deg);
double _dtan(double d) => math.tan(d * _deg);
double _dasin(double x) => math.asin(x) / _deg;
double _dacos(double x) => math.acos(x) / _deg;
double _datan2(double y, double x) => math.atan2(y, x) / _deg;
double _dacot(double x) => math.atan(1 / x) / _deg;

double _fix(double a, double b) {
  final r = a - b * (a / b).floorToDouble();
  return r < 0 ? r + b : r;
}

double _fixAngle(double a) => _fix(a, 360);
double _fixHour(double a) => _fix(a, 24);

/// Bearing to the Kaaba from true north, in degrees clockwise.
double qiblaBearing(double latitude, double longitude) {
  const kaabaLat = 21.4225;
  const kaabaLng = 39.8262;
  final dLng = kaabaLng - longitude;
  final bearing = _datan2(
    _dsin(dLng),
    _dcos(latitude) * _dtan(kaabaLat) - _dsin(latitude) * _dcos(dLng),
  );
  return _fixAngle(bearing);
}

/// "west-southwest" style name for a compass bearing.
String compassPoint(double bearing) {
  const points = [
    'north', 'north-northeast', 'northeast', 'east-northeast',
    'east', 'east-southeast', 'southeast', 'south-southeast',
    'south', 'south-southwest', 'southwest', 'west-southwest',
    'west', 'west-northwest', 'northwest', 'north-northwest',
  ];
  return points[((bearing % 360) / 22.5).round() % 16];
}
