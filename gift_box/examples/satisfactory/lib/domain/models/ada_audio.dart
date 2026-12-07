import 'package:equatable/equatable.dart';

final class const AdaAudio(
  /// The asset path of the audio file.
  final String path,
  final List<TranscriptSegment> transcript,
) extends Equatable {
  @override
  List<Object?> get props => [path, transcript];
}

/// A part of the transcript, starting at [offset]. Its text is looked up in
/// the UI by its index.
final class const TranscriptSegment([final Duration offset = .zero])
    extends Equatable {
  @override
  List<Object?> get props => [offset];
}
