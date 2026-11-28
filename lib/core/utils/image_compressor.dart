import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageCompressor {
  /// Nén và tối ưu hóa ảnh Uint8List trước khi upload lên Server
  /// - Giảm chiều tối đa xuống [maxDimension] (mặc định 1280px)
  /// - Nén chất lượng JPEG xuống [quality] (mặc định 80%)
  /// - Giúp tiết kiệm băng thông và tải lên nhanh hơn
  static Future<Uint8List> compress(
    Uint8List rawBytes, {
    int maxDimension = 1280,
    int quality = 80,
  }) async {
    try {
      if (rawBytes.isEmpty) return rawBytes;

      // Xử lý nén (dùng compute nếu trên mobile, chạy trực tiếp trên web hoặc test)
      if (kIsWeb) {
        return _processCompression({
          'bytes': rawBytes,
          'maxDimension': maxDimension,
          'quality': quality,
        });
      } else {
        return await compute(_processCompression, {
          'bytes': rawBytes,
          'maxDimension': maxDimension,
          'quality': quality,
        });
      }
    } catch (e) {
      debugPrint('[ImageCompressor] Lỗi khi nén ảnh: $e');
      return rawBytes;
    }
  }

  static Uint8List _processCompression(Map<String, dynamic> params) {
    final Uint8List bytes = params['bytes'];
    final int maxDim = params['maxDimension'];
    final int quality = params['quality'];

    final image = img.decodeImage(bytes);
    if (image == null) return bytes;

    img.Image resized = image;
    // Resize nếu chiều rộng hoặc chiều cao vượt quá maxDim
    if (image.width > maxDim || image.height > maxDim) {
      if (image.width >= image.height) {
        resized = img.copyResize(image, width: maxDim);
      } else {
        resized = img.copyResize(image, height: maxDim);
      }
    }

    // Nén sang chuẩn JPEG chất lượng cao tối ưu dung lượng
    final compressedJpg = img.encodeJpg(resized, quality: quality);
    return Uint8List.fromList(compressedJpg);
  }
}
