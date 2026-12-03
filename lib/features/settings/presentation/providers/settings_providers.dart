import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/database/database_provider.dart';

final themeModeSettingProvider = StreamProvider<ThemeMode>((ref) {
  final db = ref.watch(databaseProvider);
  return db.settingsDao.watchValue(AppConstants.settingsThemeKey).map((v) {
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  });
});

final currencySettingProvider = StreamProvider<String>((ref) {
  final db = ref.watch(databaseProvider);
  return db.settingsDao
      .watchValue(AppConstants.settingsCurrencyKey)
      .map((v) => v ?? AppConstants.currencyCode);
});

class SettingsController {
  final Ref ref;
  SettingsController(this.ref);

  Future<void> setThemeMode(ThemeMode mode) async {
    final db = ref.read(databaseProvider);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await db.settingsDao.setValue(AppConstants.settingsThemeKey, value);
  }

  Future<void> setCurrency(String code) async {
    final db = ref.read(databaseProvider);
    await db.settingsDao.setValue(AppConstants.settingsCurrencyKey, code);
  }

  Future<void> clearAllData() async {
    final db = ref.read(databaseProvider);
    await db.clearAllData();
  }
}

final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref);
});
