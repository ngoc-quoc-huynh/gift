abstract interface class GiftRepository {
  Future<bool> isOpened();

  Future<void> markOpened();
}
