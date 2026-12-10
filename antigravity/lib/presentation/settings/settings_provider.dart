import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppTextSize {
  small('Small', 0.9),
  medium('Medium', 1.0),
  large('Large', 1.15);

  const AppTextSize(this.label, this.scaleFactor);

  final String label;
  final double scaleFactor;
}

class AppLanguageOption {
  final String name;
  final Locale locale;

  const AppLanguageOption({
    required this.name,
    required this.locale,
  });
}

const List<AppLanguageOption> kSupportedAppLanguages = [
  AppLanguageOption(name: 'English', locale: Locale('en')),
  AppLanguageOption(name: 'Hindi', locale: Locale('hi')),
  AppLanguageOption(name: 'Tamil', locale: Locale('ta')),
  AppLanguageOption(name: 'Telugu', locale: Locale('te')),
  AppLanguageOption(name: 'Malayalam', locale: Locale('ml')),
  AppLanguageOption(name: 'Kannada', locale: Locale('kn')),
];

class SettingsState {
  final AppTextSize textSize;
  final String language;
  final bool criticalLevelAlerts;
  final bool thresholdBreachAlerts;
  final bool dailySummaryDigest;
  final bool stationOfflineWarnings;
  final bool alertSoundEnabled;
  final bool autoSyncData;
  final DateTime lastUpdated;

  const SettingsState({
    this.textSize = AppTextSize.medium,
    this.language = 'English',
    this.criticalLevelAlerts = true,
    this.thresholdBreachAlerts = true,
    this.dailySummaryDigest = false,
    this.stationOfflineWarnings = true,
    this.alertSoundEnabled = true,
    this.autoSyncData = true,
    required this.lastUpdated,
  });

  Locale get locale {
    for (final option in kSupportedAppLanguages) {
      if (option.name == language) {
        return option.locale;
      }
    }
    return const Locale('en');
  }

  SettingsState copyWith({
    AppTextSize? textSize,
    String? language,
    bool? criticalLevelAlerts,
    bool? thresholdBreachAlerts,
    bool? dailySummaryDigest,
    bool? stationOfflineWarnings,
    bool? alertSoundEnabled,
    bool? autoSyncData,
    DateTime? lastUpdated,
  }) {
    return SettingsState(
      textSize: textSize ?? this.textSize,
      language: language ?? this.language,
      criticalLevelAlerts: criticalLevelAlerts ?? this.criticalLevelAlerts,
      thresholdBreachAlerts:
          thresholdBreachAlerts ?? this.thresholdBreachAlerts,
      dailySummaryDigest: dailySummaryDigest ?? this.dailySummaryDigest,
      stationOfflineWarnings:
          stationOfflineWarnings ?? this.stationOfflineWarnings,
      alertSoundEnabled: alertSoundEnabled ?? this.alertSoundEnabled,
      autoSyncData: autoSyncData ?? this.autoSyncData,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  static const String textSizeKey = 'settings_text_size';
  static const String languageKey = 'settings_language';
  static const String criticalAlertsKey = 'critical_alerts_enabled';
  static const String thresholdAlertsKey = 'settings_threshold_alerts';
  static const String dailyDigestKey = 'settings_daily_summary_digest';
  static const String offlineWarningsKey = 'settings_station_offline_warnings';
  static const String alertSoundKey = 'settings_alert_sound_enabled';
  static const String autoSyncKey = 'settings_auto_sync_data';
  static const String lastUpdatedKey = 'settings_last_updated_ms';

  final Set<String> _dirtyKeys = <String>{};

  @override
  SettingsState build() {
    _dirtyKeys.clear();
    unawaited(_loadSettings());
    return SettingsState(lastUpdated: DateTime.now());
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final textSizeIndex = prefs.getInt(textSizeKey) ?? AppTextSize.medium.index;
    final safeTextSizeIndex =
        textSizeIndex.clamp(0, AppTextSize.values.length - 1);

    final savedLanguage = prefs.getString(languageKey) ?? 'English';
    final isSupportedLanguage =
        kSupportedAppLanguages.any((item) => item.name == savedLanguage);

    final lastUpdatedMs = prefs.getInt(lastUpdatedKey);
    final lastUpdated = lastUpdatedMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lastUpdatedMs)
        : state.lastUpdated;

    if (lastUpdatedMs == null && !_dirtyKeys.contains(lastUpdatedKey)) {
      await prefs.setInt(lastUpdatedKey, lastUpdated.millisecondsSinceEpoch);
    }

    state = state.copyWith(
      textSize: _dirtyKeys.contains(textSizeKey)
          ? null
          : AppTextSize.values[safeTextSizeIndex],
      language: _dirtyKeys.contains(languageKey)
          ? null
          : (isSupportedLanguage ? savedLanguage : 'English'),
      criticalLevelAlerts: _dirtyKeys.contains(criticalAlertsKey)
          ? null
          : (prefs.getBool(criticalAlertsKey) ?? true),
      thresholdBreachAlerts: _dirtyKeys.contains(thresholdAlertsKey)
          ? null
          : (prefs.getBool(thresholdAlertsKey) ?? true),
      dailySummaryDigest: _dirtyKeys.contains(dailyDigestKey)
          ? null
          : (prefs.getBool(dailyDigestKey) ?? false),
      stationOfflineWarnings: _dirtyKeys.contains(offlineWarningsKey)
          ? null
          : (prefs.getBool(offlineWarningsKey) ?? true),
      alertSoundEnabled: _dirtyKeys.contains(alertSoundKey)
          ? null
          : (prefs.getBool(alertSoundKey) ?? true),
      autoSyncData: _dirtyKeys.contains(autoSyncKey)
          ? null
          : (prefs.getBool(autoSyncKey) ?? true),
      lastUpdated:
          _dirtyKeys.contains(lastUpdatedKey) ? null : lastUpdated,
    );
  }

  Future<void> setTextSize(AppTextSize textSize) async {
    _dirtyKeys.add(textSizeKey);
    state = state.copyWith(textSize: textSize);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(textSizeKey, textSize.index);
  }

  Future<void> setLanguage(String language) async {
    _dirtyKeys.add(languageKey);
    state = state.copyWith(language: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(languageKey, language);
  }

  Future<void> setCriticalLevelAlerts(bool enabled) async {
    _dirtyKeys.add(criticalAlertsKey);
    state = state.copyWith(criticalLevelAlerts: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(criticalAlertsKey, enabled);
  }

  Future<void> setThresholdBreachAlerts(bool enabled) async {
    _dirtyKeys.add(thresholdAlertsKey);
    state = state.copyWith(thresholdBreachAlerts: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(thresholdAlertsKey, enabled);
  }

  Future<void> setDailySummaryDigest(bool enabled) async {
    _dirtyKeys.add(dailyDigestKey);
    state = state.copyWith(dailySummaryDigest: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(dailyDigestKey, enabled);
  }

  Future<void> setStationOfflineWarnings(bool enabled) async {
    _dirtyKeys.add(offlineWarningsKey);
    state = state.copyWith(stationOfflineWarnings: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(offlineWarningsKey, enabled);
  }

  Future<void> setAlertSoundEnabled(bool enabled) async {
    _dirtyKeys.add(alertSoundKey);
    state = state.copyWith(alertSoundEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(alertSoundKey, enabled);
  }

  Future<void> setAutoSyncData(bool enabled) async {
    final now = DateTime.now();
    _dirtyKeys.add(autoSyncKey);
    if (enabled) {
      _dirtyKeys.add(lastUpdatedKey);
    }
    state = state.copyWith(
      autoSyncData: enabled,
      lastUpdated: enabled ? now : state.lastUpdated,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoSyncKey, enabled);
    if (enabled) {
      await prefs.setInt(lastUpdatedKey, now.millisecondsSinceEpoch);
    }
  }

  Future<void> markSynced() async {
    final now = DateTime.now();
    _dirtyKeys.add(lastUpdatedKey);
    state = state.copyWith(lastUpdated: now);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(lastUpdatedKey, now.millisecondsSinceEpoch);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
