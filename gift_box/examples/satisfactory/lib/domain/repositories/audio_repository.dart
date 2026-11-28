abstract interface class AudioRepository {
  const AudioRepository();

  /// Creates a player. Dispose it when done.
  AudioPlayback createPlayback();
}

abstract interface class AudioPlayback {
  const AudioPlayback();

  /// The current playback position.
  Stream<Duration> get positions;

  /// Plays the asset at [path] and completes when it has finished.
  Future<void> play(String path);

  /// Starts playing [paths] in a loop without waiting.
  Future<void> playLoop(List<String> paths);

  Future<void> setVolume(double volume);

  Future<void> dispose();
}
