/// Calculation conventions for Fajr and Isha, and the Asr shadow rule.
library;

enum CalculationMethod {
  karachi('University of Islamic Sciences, Karachi', fajrAngle: 18, ishaAngle: 18),
  muslimWorldLeague('Muslim World League', fajrAngle: 18, ishaAngle: 17),
  isna('Islamic Society of North America', fajrAngle: 15, ishaAngle: 15),
  egypt('Egyptian General Authority of Survey', fajrAngle: 19.5, ishaAngle: 17.5),
  ummAlQura('Umm al-Qura, Makkah', fajrAngle: 18.5, ishaMinutesAfterMaghrib: 90);

  const CalculationMethod(
    this.label, {
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
  });

  final String label;

  /// Sun depression below the horizon, in degrees.
  final double fajrAngle;
  final double? ishaAngle;

  /// Used instead of [ishaAngle] by methods that fix Isha after Maghrib.
  final int? ishaMinutesAfterMaghrib;
}

enum AsrMethod {
  /// Shafi'i, Maliki and Hanbali: shadow length equals the object's height.
  standard('Standard', 1),

  /// Hanafi: shadow length is twice the object's height. Used in most of Pakistan.
  hanafi('Hanafi', 2);

  const AsrMethod(this.label, this.shadowFactor);

  final String label;
  final int shadowFactor;
}

enum Prayer {
  fajr('Fajr'),
  sunrise('Sunrise'),
  dhuhr('Dhuhr'),
  asr('Asr'),
  maghrib('Maghrib'),
  isha('Isha');

  const Prayer(this.label);

  final String label;

  /// Sunrise ends the Fajr window; it is not itself a prayer.
  bool get isPrayer => this != Prayer.sunrise;
}
