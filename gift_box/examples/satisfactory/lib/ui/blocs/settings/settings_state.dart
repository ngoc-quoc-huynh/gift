part of 'settings_cubit.dart';

sealed class const SettingsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const SettingsInitial() extends SettingsState;

final class const SettingsFeedbackInProgress() extends SettingsState;

final class const SettingsFeedbackOnFailure() extends SettingsState;
