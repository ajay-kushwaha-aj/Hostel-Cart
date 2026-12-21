import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/group_orders/domain/group_order_models.dart';

enum AppLanguage {
  english('en', 'English'),
  hindi('hi', 'हिन्दी (Hindi)');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;
}

class AppSettingsState {
  const AppSettingsState({
    this.themeMode = ThemeMode.light,
    this.language = AppLanguage.english,
    this.defaultPrivateCartMode = true,
    this.defaultSplitMethod = SplitMethod.equal,
    this.groupUpdatesEnabled = true,
    this.consentAlertsEnabled = true,
    this.lockAlertsEnabled = true,
    this.reconciliationAlertsEnabled = true,
    this.supportUpdatesEnabled = true,
    this.analyticsOptIn = false,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final bool defaultPrivateCartMode;
  final SplitMethod defaultSplitMethod;
  final bool groupUpdatesEnabled;
  final bool consentAlertsEnabled;
  final bool lockAlertsEnabled;
  final bool reconciliationAlertsEnabled;
  final bool supportUpdatesEnabled;
  final bool analyticsOptIn;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    bool? defaultPrivateCartMode,
    SplitMethod? defaultSplitMethod,
    bool? groupUpdatesEnabled,
    bool? consentAlertsEnabled,
    bool? lockAlertsEnabled,
    bool? reconciliationAlertsEnabled,
    bool? supportUpdatesEnabled,
    bool? analyticsOptIn,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      defaultPrivateCartMode:
          defaultPrivateCartMode ?? this.defaultPrivateCartMode,
      defaultSplitMethod: defaultSplitMethod ?? this.defaultSplitMethod,
      groupUpdatesEnabled: groupUpdatesEnabled ?? this.groupUpdatesEnabled,
      consentAlertsEnabled: consentAlertsEnabled ?? this.consentAlertsEnabled,
      lockAlertsEnabled: lockAlertsEnabled ?? this.lockAlertsEnabled,
      reconciliationAlertsEnabled:
          reconciliationAlertsEnabled ?? this.reconciliationAlertsEnabled,
      supportUpdatesEnabled:
          supportUpdatesEnabled ?? this.supportUpdatesEnabled,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
    );
  }
}

class AppSettingsController extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() => const AppSettingsState();

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setLanguage(AppLanguage language) {
    state = state.copyWith(language: language);
  }

  void setDefaultPrivateCartMode(bool enabled) {
    state = state.copyWith(defaultPrivateCartMode: enabled);
  }

  void setDefaultSplitMethod(SplitMethod method) {
    state = state.copyWith(defaultSplitMethod: method);
  }

  void setGroupUpdates(bool enabled) {
    state = state.copyWith(groupUpdatesEnabled: enabled);
  }

  void setConsentAlerts(bool enabled) {
    state = state.copyWith(consentAlertsEnabled: enabled);
  }

  void setLockAlerts(bool enabled) {
    state = state.copyWith(lockAlertsEnabled: enabled);
  }

  void setReconciliationAlerts(bool enabled) {
    state = state.copyWith(reconciliationAlertsEnabled: enabled);
  }

  void setSupportUpdates(bool enabled) {
    state = state.copyWith(supportUpdatesEnabled: enabled);
  }

  void setAnalyticsOptIn(bool enabled) {
    state = state.copyWith(analyticsOptIn: enabled);
  }

  void resetToDefaults() {
    state = const AppSettingsState();
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettingsState>(
      AppSettingsController.new,
    );
