import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/infrastructure/media/image_compressor.dart';

void main() {
  test('長辺を 2048 に縮め、縦横比を保つ', () {
    expect(
      scaledImageSize(4000, 3000),
      (width: 2048, height: 1536),
    );
    expect(
      scaledImageSize(3000, 4000),
      (width: 1536, height: 2048),
    );
  });

  test('小さい画像は拡大しない', () {
    expect(scaledImageSize(1000, 500), (width: 1000, height: 500));
    expect(scaledImageSize(2048, 100), (width: 2048, height: 100));
  });

  test('壊れた寸法は指定サイズを返す', () {
    expect(scaledImageSize(0, 100), (width: 2048, height: 2048));
    expect(
      scaledImageSize(100, -1, maxDimension: 1024),
      (width: 1024, height: 1024),
    );
  });
}
