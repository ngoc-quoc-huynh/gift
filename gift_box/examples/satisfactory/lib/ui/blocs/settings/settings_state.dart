part of 'settings_cubit.dart';

@immutable
sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

final class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

final class SettingsFeedbackOnFailure extends SettingsState {
  const SettingsFeedbackOnFailure();
}
