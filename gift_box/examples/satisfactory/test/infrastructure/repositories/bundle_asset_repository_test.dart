import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/bundle_asset_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final repository = BundleAssetRepository(rootBundle);

  test('loadImagePaths returns only carousel images.', () async {
    final paths = await repository.loadImagePaths();

    expect(paths, isNotEmpty);
    expect(
      paths,
      everyElement(
        allOf(startsWith('assets/images/carousel'), endsWith('.webp')),
      ),
    );
  });

  test('loadMusicTapePaths returns only music tape tracks.', () async {
    final paths = await repository.loadMusicTapePaths();

    expect(paths, isNotEmpty);
    expect(
      paths,
      everyElement(
        allOf(startsWith('assets/audios/music_tape'), endsWith('.mp3')),
      ),
    );
  });
}
