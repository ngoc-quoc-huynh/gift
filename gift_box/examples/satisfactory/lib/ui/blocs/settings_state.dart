part of 'settings_cubit.dart';

@immutable
final class SettingsState extends Equatable {
  const SettingsState({required this.version});

  final String version;

  @override
  List<Object?> get props => [version];
}
