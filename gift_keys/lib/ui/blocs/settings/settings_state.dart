part of 'settings_cubit.dart';

sealed class const SettingsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const SettingsInitial() extends SettingsState;

final class const SettingsCacheOnSuccess() extends SettingsState;

final class const SettingsCacheOnFailure() extends SettingsState;

final class const SettingsFeedbackOnFailure() extends SettingsState;

final class const SettingsResetOnSuccess() extends SettingsState;

final class const SettingsResetOnFailure() extends SettingsState;
