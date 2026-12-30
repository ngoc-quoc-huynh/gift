abstract interface class AudioRepository {
  /// Creates a player. Dispose it when done.
  AudioPlayback createPlayback();
}

abstract interface class AudioPlayback {
  Stream<Duration> get positions;

  /// Loads the asset at [path], so [positions] restart from zero.
  Future<void> load(String path);

  /// Plays the loaded asset and completes when it has finished or the playback
  /// is disposed.
  Future<void> play();

  /// Starts playing [paths] in a loop without waiting.
  Future<void> playLoop(List<String> paths);

  Future<void> pause();

  /// Completes when the playback ends or stops, not when it starts.
  Future<void> resume();

  Future<void> setVolume(double volume);

  Future<void> dispose();
}
