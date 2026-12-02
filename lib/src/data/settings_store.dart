import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../prayer/methods.dart';
import 'cities.dart';

/// User choices, saved between launches.
class SettingsStore extends ChangeNotifier {
  SettingsStore({SharedPreferencesAsync? prefs}) : _prefs = prefs;

  static const _cityKey = 'city';
  static const _methodKey = 'method';
  static const _asrKey = 'asr';

  final SharedPreferencesAsync? _prefs;

  City city = cities.firstWhere((c) => c.name == 'Faisalabad');
  CalculationMethod method = CalculationMethod.karachi;
  AsrMethod asr = AsrMethod.hanafi;

  Future<void> load() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final cityName = await prefs.getString(_cityKey);
    final methodName = await prefs.getString(_methodKey);
    final asrName = await prefs.getString(_asrKey);
    city = cities.firstWhere((c) => c.name == cityName, orElse: () => city);
    method = CalculationMethod.values.asNameMap()[methodName] ?? method;
    asr = AsrMethod.values.asNameMap()[asrName] ?? asr;
    notifyListeners();
  }

  Future<void> setCity(City value) async {
    city = value;
    notifyListeners();
    await _prefs?.setString(_cityKey, value.name);
  }

  Future<void> setMethod(CalculationMethod value) async {
    method = value;
    notifyListeners();
    await _prefs?.setString(_methodKey, value.name);
  }

  Future<void> setAsr(AsrMethod value) async {
    asr = value;
    notifyListeners();
    await _prefs?.setString(_asrKey, value.name);
  }
}
