part of 'settings_cubit.dart';

@immutable
final class const SettingsState({required final String version})
    extends Equatable {
  @override
  List<Object?> get props => [version];
}
