import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';

final class AdaAudio extends Equatable {
  const AdaAudio(this.asset, this.transcript);

  final Asset asset;
  final List<TranscriptSegment> transcript;

  @override
  List<Object?> get props => [asset, transcript];
}

/// A part of the transcript, starting at [offset]. Its text is looked up in
/// the UI by its index.
final class TranscriptSegment extends Equatable {
  const TranscriptSegment([this.offset = Duration.zero]);

  final Duration offset;

  @override
  List<Object?> get props => [offset];
}
