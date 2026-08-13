import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

class AppController extends ChangeNotifier {
  AppController({bool persistence = true})
    : _preferences = persistence ? SharedPreferencesAsync() : null;

  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';
  static const _unitsKey = 'unit_system';
  static const _favoritesKey = 'favorites';
  static const _historyKey = 'calculation_history';
  static const _recentsKey = 'recent_routes';
  static const _currencyKey = 'currency_cache';

  final SharedPreferencesAsync? _preferences;

  ThemeMode themeMode = ThemeMode.light;
  AppLanguage language = AppLanguage.english;
  UnitSystem unitSystem = UnitSystem.metric;
  final Set<String> favorites = <String>{};
  final List<CalculationRecord> history = <CalculationRecord>[];
  final List<String> recentRoutes = <String>[];
  final Map<String, CurrencyCacheEntry> currencyCache =
      <String, CurrencyCacheEntry>{};

  CalculationRecord? _lastDeleted;
  int? _lastDeletedIndex;

  bool get isFilipino => language == AppLanguage.filipino;

  Future<void> load() async {
    final preferences = _preferences;
    if (preferences == null) {
      notifyListeners();
      return;
    }
    try {
      themeMode = (await preferences.getString(_themeKey)) == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      language = (await preferences.getString(_languageKey)) == 'filipino'
          ? AppLanguage.filipino
          : AppLanguage.english;
      unitSystem = (await preferences.getString(_unitsKey)) == 'imperial'
          ? UnitSystem.imperial
          : UnitSystem.metric;
      favorites
        ..clear()
        ..addAll(await preferences.getStringList(_favoritesKey) ?? const []);
      history
        ..clear()
        ..addAll(
          CalculationRecord.decodeList(
            await preferences.getString(_historyKey),
          ),
        );
      recentRoutes
        ..clear()
        ..addAll(await preferences.getStringList(_recentsKey) ?? const []);
      final cached = await preferences.getString(_currencyKey);
      if (cached != null) {
        for (final raw in jsonDecode(cached) as List) {
          final entry = CurrencyCacheEntry.fromJson(
            Map<String, Object?>.from(raw as Map),
          );
          currencyCache[entry.pair] = entry;
        }
      }
    } catch (_) {
      // Keep safe defaults if local preferences are unavailable or malformed.
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
    await _preferences?.setString(
      _themeKey,
      value == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    notifyListeners();
    await _preferences?.setString(_languageKey, value.name);
  }

  Future<void> setUnitSystem(UnitSystem value) async {
    unitSystem = value;
    notifyListeners();
    await _preferences?.setString(_unitsKey, value.name);
  }

  Future<void> toggleFavorite(String route) async {
    favorites.contains(route) ? favorites.remove(route) : favorites.add(route);
    notifyListeners();
    await _preferences?.setStringList(_favoritesKey, favorites.toList());
  }

  Future<void> recordRoute(String route) async {
    recentRoutes.remove(route);
    recentRoutes.insert(0, route);
    if (recentRoutes.length > 5) recentRoutes.removeLast();
    notifyListeners();
    await _preferences?.setStringList(_recentsKey, recentRoutes);
  }

  Future<void> saveCalculation(CalculationRecord record) async {
    history.insert(0, record);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> deleteCalculation(int index) async {
    _lastDeletedIndex = index;
    _lastDeleted = history.removeAt(index);
    notifyListeners();
    await _saveHistory();
  }

  Future<bool> undoDelete() async {
    if (_lastDeleted == null) return false;
    history.insert(
      (_lastDeletedIndex ?? 0).clamp(0, history.length),
      _lastDeleted!,
    );
    _lastDeleted = null;
    _lastDeletedIndex = null;
    notifyListeners();
    await _saveHistory();
    return true;
  }

  Future<void> clearHistory() async {
    history.clear();
    notifyListeners();
    await _saveHistory();
  }

  Future<void> cacheCurrency(CurrencyCacheEntry entry) async {
    currencyCache[entry.pair] = entry;
    await _preferences?.setString(
      _currencyKey,
      jsonEncode(currencyCache.values.map((entry) => entry.toJson()).toList()),
    );
  }

  CurrencyCacheEntry? cachedCurrency(String from, String to) =>
      currencyCache['$from-$to'];

  Future<void> _saveHistory() async {
    await _preferences?.setString(
      _historyKey,
      CalculationRecord.encodeList(history),
    );
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    required AppController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static AppController of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
    }
    return context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
  }
}
