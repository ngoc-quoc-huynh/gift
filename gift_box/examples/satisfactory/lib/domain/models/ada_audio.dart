import 'package:equatable/equatable.dart';

final class const AdaAudio(
  final String path,

  /// When each transcript segment starts. The UI looks up its text by index.
  final List<Duration> segmentOffsets,
) extends Equatable {
  @override
  List<Object?> get props => [path, segmentOffsets];
}
