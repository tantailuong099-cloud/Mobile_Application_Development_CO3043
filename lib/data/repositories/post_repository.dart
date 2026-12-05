import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/image_compressor.dart';
import '../models/post_model.dart';

class UploadIntentResult {
  final String uploadUrl;
  final String objectKey;
  final int expiresInSeconds;

  UploadIntentResult({
    required this.uploadUrl,
    required this.objectKey,
    required this.expiresInSeconds,
  });

  factory UploadIntentResult.fromJson(Map<String, dynamic> json) {
    return UploadIntentResult(
      uploadUrl: json['uploadUrl'] ?? json['signedUploadUrl'] ?? '',
      objectKey: json['objectKey'] ?? '',
      expiresInSeconds: json['expiresInSeconds'] ?? 900,
    );
  }
}

class R2UploadResult {
  final String url;
  final String objectKey;
  final int byteSize;

  R2UploadResult({
    required this.url,
    required this.objectKey,
    required this.byteSize,
  });

  factory R2UploadResult.fromJson(Map<String, dynamic> json) {
    return R2UploadResult(
      url: json['url'] ?? json['imageUrl'] ?? '',
      objectKey: json['objectKey'] ?? '',
      byteSize: json['byteSize'] is int ? json['byteSize'] as int : 0,
    );
  }
}

class TimelineResult {
  final List<PostModel> items;
  final String? nextCursor;

  TimelineResult({
    required this.items,
    this.nextCursor,
  });
}

class PostRepository {
  final DioClient _dioClient;

  PostRepository(this._dioClient);

  Dio get _dio => _dioClient.dio;

  Future<UploadIntentResult> createUploadIntent({
    required String groupId,
    required String challengeId,
    required String mimeType,
    required int byteSize,
  }) async {
    final response = await _dio.post(
      '/groups/$groupId/upload-intents',
      data: {
        'challengeId': challengeId,
        'mimeType': mimeType,
        'byteSize': byteSize,
        'checksumSha256': 'dummy-checksum-mobile',
      },
    );
    return UploadIntentResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<R2UploadResult> uploadToR2({
    required File file,
    String? folder,
  }) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    final response = await _dio.post(
      '/r2/upload',
      data: formData,
      queryParameters: {
        if (folder != null) 'folder': folder,
      },
    );

    final rawData = response.data;
    final data = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
        ? (rawData['data'] as Map<String, dynamic>)
        : (rawData as Map<String, dynamic>);
    return R2UploadResult.fromJson(data);
  }

  Future<R2UploadResult> uploadFile({
    required String uploadUrl,
    required String objectKey,
    required File file,
  }) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'objectKey': objectKey,
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    // uploadUrl is '/api/v1/upload' or absolute URL
    final response = await _dio.post(uploadUrl, data: formData);
    final rawData = response.data;
    final data = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
        ? (rawData['data'] as Map<String, dynamic>)
        : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});

    return R2UploadResult(
      url: data['url'] ?? data['imageUrl'] ?? '',
      objectKey: data['objectKey'] ?? objectKey,
      byteSize: data['byteSize'] ?? await file.length(),
    );
  }

  Future<PostModel> submitPostWithFile({
    required String groupId,
    required String challengeId,
    File? file,
    Uint8List? bytes,
    String? fileName,
    String? caption,
    bool replace = false,
  }) async {
    Uint8List rawBytes;
    String finalName = fileName ?? 'photo.jpg';

    if (bytes != null) {
      rawBytes = bytes;
    } else if (file != null) {
      rawBytes = await file.readAsBytes();
      finalName = fileName ?? file.path.split(RegExp(r'[\\/]')).last;
    } else {
      throw Exception('No image data provided');
    }

    // Nén ảnh trước khi gửi lên server
    final compressedBytes = await ImageCompressor.compress(rawBytes);

    final multipartFile = MultipartFile.fromBytes(
      compressedBytes,
      filename: finalName.endsWith('.jpg') || finalName.endsWith('.jpeg')
          ? finalName
          : '$finalName.jpg',
    );

    final formData = FormData.fromMap({
      'file': multipartFile,
      'challengeId': challengeId,
      if (caption != null && caption.isNotEmpty) 'caption': caption,
      'replace': replace.toString(),
    });

    final response = await _dio.post(
      '/groups/$groupId/posts',
      data: formData,
    );
    return PostModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PostModel> createPost({
    required String groupId,
    required String challengeId,
    required String objectKey,
    String? imageUrl,
    int? byteSize,
    String? caption,
    bool replace = false,
  }) async {
    final response = await _dio.post(
      '/groups/$groupId/posts',
      data: {
        'challengeId': challengeId,
        'objectKey': objectKey,
        if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        if (byteSize != null) 'byteSize': byteSize,
        if (caption != null && caption.isNotEmpty) 'caption': caption,
        'replace': replace,
      },
    );
    return PostModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TimelineResult> getTimeline({
    required String groupId,
    int limit = 20,
    String? cursor,
    String? date,
  }) async {
    final queryParams = <String, dynamic>{'limit': limit};
    if (cursor != null) queryParams['cursor'] = cursor;
    if (date != null && date.isNotEmpty) queryParams['date'] = date;

    final response = await _dio.get(
      '/groups/$groupId/timeline',
      queryParameters: queryParams,
    );

    final data = response.data as Map<String, dynamic>;
    final itemsJson = data['items'] as List? ?? [];
    final items = itemsJson.map((e) => PostModel.fromJson(e as Map<String, dynamic>)).toList();
    final nextCursor = data['nextCursor'] as String?;

    return TimelineResult(items: items, nextCursor: nextCursor);
  }

  Future<String> getImageUrl(String postId) async {
    final response = await _dio.get('/posts/$postId/image-url');
    final data = response.data as Map<String, dynamic>;
    return data['url'] ?? '';
  }

  Future<int> addReaction(String groupId, String postId) async {
    final response = await _dio.put('/groups/$groupId/posts/$postId/reaction');
    final data = response.data as Map<String, dynamic>;
    return data['count'] ?? 1;
  }

  Future<int> removeReaction(String groupId, String postId) async {
    final response = await _dio.delete('/groups/$groupId/posts/$postId/reaction');
    final data = response.data as Map<String, dynamic>;
    return data['count'] ?? 0;
  }
}
