import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:daily_crew/core/utils/image_compressor.dart';

void main() {
  group('ImageCompressor Unit Tests', () {
    test('compress() handles empty bytes gracefully', () async {
      final empty = Uint8List(0);
      final result = await ImageCompressor.compress(empty);
      expect(result.isEmpty, isTrue);
    });

    test('compress() correctly encodes and compresses large test image', () async {
      // Create a dummy high-res image (1600x1200)
      final rawImage = img.Image(width: 1600, height: 1200);
      img.fill(rawImage, color: img.ColorRgb8(255, 100, 100));
      final rawBytes = Uint8List.fromList(img.encodePng(rawImage));

      // Run compression targeting maxDimension: 1000 and quality: 75
      final compressedBytes = await ImageCompressor.compress(
        rawBytes,
        maxDimension: 1000,
        quality: 75,
      );

      // Decode the output image to verify constraints
      final decoded = img.decodeImage(compressedBytes);
      expect(decoded, isNotNull);
      expect(decoded!.width <= 1000, isTrue);
      expect(decoded.height <= 1000, isTrue);
    });
  });
}
