abstract interface class HapticsRepository {
  const HapticsRepository();

  Future<void> vibrate();
}
