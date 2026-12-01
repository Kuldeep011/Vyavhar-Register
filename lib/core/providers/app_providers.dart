import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../data/models/summary_models.dart';
import '../../data/repositories/vyavhar_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider<VyavharRepository>((ref) {
  return VyavharRepository(ref.watch(databaseProvider));
});

/// Locale state: defaults to Hindi ('hi').
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._prefs)
      : super(Locale(_prefs.getString(_key) ?? 'hi'));

  static const _key = 'app_locale';
  final SharedPreferences _prefs;

  Future<void> setLocale(String code) async {
    await _prefs.setString(_key, code);
    state = Locale(code);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.watch(sharedPreferencesProvider));
});

/// Pro status state (cached locally, synced with Google Play Billing).
class ProStatusNotifier extends StateNotifier<bool> {
  ProStatusNotifier(this._prefs)
      : super(_prefs.getBool(_key) ?? false);

  static const _key = 'is_pro_unlocked';
  final SharedPreferences _prefs;

  Future<void> setPro(bool value) async {
    await _prefs.setBool(_key, value);
    state = value;
  }
}

final isProProvider = StateNotifierProvider<ProStatusNotifier, bool>((ref) {
  return ProStatusNotifier(ref.watch(sharedPreferencesProvider));
});

/// App Lock enabled state.
class AppLockNotifier extends StateNotifier<bool> {
  AppLockNotifier(this._prefs)
      : super(_prefs.getBool(_key) ?? false);

  static const _key = 'app_lock_enabled';
  final SharedPreferences _prefs;

  Future<void> setEnabled(bool value) async {
    await _prefs.setBool(_key, value);
    state = value;
  }
}

final appLockEnabledProvider =
    StateNotifierProvider<AppLockNotifier, bool>((ref) {
  return AppLockNotifier(ref.watch(sharedPreferencesProvider));
});

/// Refreshable list of events with their live totals.
final eventsWithTotalsProvider =
    FutureProvider<List<EventWithTotals>>((ref) async {
  return ref.watch(repositoryProvider).watchOrFetchEventsWithTotals();
});

/// Event count provider for free-tier limit checks.
final eventCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(repositoryProvider).getEventCount();
});
