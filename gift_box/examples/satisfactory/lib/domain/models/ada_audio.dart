import 'package:equatable/equatable.dart';

final class AdaAudio extends Equatable {
  const AdaAudio(this.path, this.transcript);

  /// The asset path of the audio file.
  final String path;
  final List<TranscriptSegment> transcript;

  @override
  List<Object?> get props => [path, transcript];
}

/// A part of the transcript, starting at [offset]. Its text is looked up in
/// the UI by its index.
final class TranscriptSegment extends Equatable {
  const TranscriptSegment([this.offset = Duration.zero]);

  final Duration offset;

  @override
  List<Object?> get props => [offset];
}
