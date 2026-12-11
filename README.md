# Salah Times

A Flutter app that calculates the five daily prayer times on the device for cities across Pakistan, with a countdown to the next prayer and the Qibla direction. No internet connection or location permission is needed.

**Live demo:** [umair935.github.io/salah-times-flutter/](https://umair935.github.io/salah-times-flutter/)

[![Flutter CI](https://github.com/umair935/salah-times-flutter/actions/workflows/flutter.yml/badge.svg)](https://github.com/umair935/salah-times-flutter/actions/workflows/flutter.yml)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?style=flat&logo=dart&logoColor=white)
![Offline](https://img.shields.io/badge/works-offline-0E7C66?style=flat)

<p align="center"><img src="docs/images/poster.jpg" alt="Salah Times overview" width="460"></p>

## Screenshots

<p>
  <img src="docs/images/01-today-s-prayers-at-a-glance.jpg" alt="Today's prayers at a glance" width="49%">
  <img src="docs/images/02-22-cities-across-pakistan.jpg" alt="22 cities across Pakistan" width="49%">
  <img src="docs/images/03-any-day-any-city.jpg" alt="Any day, any city" width="49%">
  <img src="docs/images/04-the-method-most-of-pakistan-follows.jpg" alt="The method most of Pakistan follows" width="49%">
</p>

## Features

- Fajr, Sunrise, Dhuhr, Asr, Maghrib and Isha for 22 Pakistani cities, searchable by city or province
- Live countdown to the next prayer, rolling over to tomorrow's Fajr after Isha
- Browse any day forwards or backwards
- Qibla bearing from true north with a compass card
- Calculation methods: University of Islamic Sciences Karachi (default), Muslim World League, ISNA, Egyptian General Authority and Umm al-Qura
- Hanafi (default) or standard Asr
- Choices are remembered; light and dark theme follow the system

## Accuracy

Times are computed with the standard astronomical method used by PrayTimes and most prayer apps: the sun's declination and the equation of time come from the Julian date, and each prayer is the moment the sun reaches a set angle below the horizon (for example 18° for Fajr and Isha with the Karachi method), or, for Asr, when a shadow reaches one or two times an object's length.

The tests check the results against published timetables for Lahore on three dates and two methods; every time is within one minute. Local mosques often add a few precautionary minutes, especially to Maghrib, so their announced times can be slightly later.

All calculation happens in UTC and is shown in Pakistan Standard Time (UTC+5, no daylight saving), so the app shows correct Pakistani times even if the phone is set to another time zone.

## Project structure

```
lib/
  main.dart                     loads saved settings and starts the app
  src/
    prayer/prayer_times.dart    astronomy, prayer times, next/current prayer, Qibla bearing
    prayer/methods.dart         calculation methods, Asr rule, prayer names
    data/cities.dart            Pakistani cities with coordinates
    data/settings_store.dart    city, method and Asr choice, saved with shared_preferences
    screens/                    home, city picker, settings
    widgets/qibla_compass.dart  compass card drawn with CustomPainter
test/
  prayer_times_test.dart  widget_test.dart
```

## Getting started

Requires Flutter 3.47 or newer (Material widgets come from the standalone `material_ui` package).

```bash
git clone https://github.com/umair935/salah-times-flutter.git
cd salah-times-flutter
flutter create . --platforms=android,ios,web   # generates the platform folders
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

GitHub Actions runs `flutter analyze` and `flutter test`, then builds the web app and a release APK as workflow artifacts.

## Author

**Umair Aslam** · [GitHub](https://github.com/umair935) · [Portfolio](https://umair935-portfolio.vercel.app)
