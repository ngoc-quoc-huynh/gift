part of 'settings_cubit.dart';

sealed class const SettingsState({required final String version})
    extends Equatable {
  @override
  List<Object?> get props => [version];
}

final class const SettingsInitial({required super.version})
    extends SettingsState;

final class const SettingsCacheOnSuccess({required super.version})
    extends SettingsState;

final class const SettingsCacheOnFailure({required super.version})
    extends SettingsState;

final class const SettingsFeedbackOnFailure({required super.version})
    extends SettingsState;

final class const SettingsResetOnSuccess({required super.version})
    extends SettingsState;

final class const SettingsResetOnFailure({required super.version})
    extends SettingsState;
