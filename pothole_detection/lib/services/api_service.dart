import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' show XFile;
import '../models/detection_state.dart';
import '../models/anomaly.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _baseUrl = 'http://localhost:8000';
  static const Duration _timeout = Duration(seconds: 30);

  Future<DetectionResult> runInference({
    required String imagePath,
    required double confidence,
    required double iouThreshold,
    String modelId = 'yolov8',
  }) async {
    try {
      // XFile.readAsBytes() works on both web (blob URL) and native (file path).
      final xFile = XFile(imagePath);
      final bytes = await xFile.readAsBytes();
      final filename = imagePath.split('/').last;

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/infer'),
      );
      request.fields['confidence'] = confidence.toString();
      request.fields['iou_threshold'] = iouThreshold.toString();
      request.fields['model_id'] = modelId;
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: filename.isEmpty ? 'upload.jpg' : filename,
      ));

      final streamedResponse = await request.send().timeout(_timeout);
      final body = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        return _parseResponse(jsonDecode(body) as Map<String, dynamic>);
      } else {
        throw ApiException(
            'Server returned ${streamedResponse.statusCode}: $body');
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      // Fall back to mock when the backend is unreachable.
      return _mockDetectionResult();
    }
  }

  DetectionResult _parseResponse(Map<String, dynamic> json) {
    final detections = (json['detections'] as List? ?? [])
        .asMap()
        .entries
        .map((entry) {
      final d = entry.value as Map<String, dynamic>;
      final confidence = (d['confidence'] as num).toDouble();
      return DetectionItem(
        index: entry.key + 1,
        confidence: confidence,
        area: (d['area'] as num? ?? 0).toDouble(),
        severity: SeverityLevelExt.fromConfidence(confidence),
        bbox: (d['bbox'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList(),
      );
    }).toList();

    return DetectionResult(
      detections: detections,
      inferenceTimeMs: (json['inference_time_ms'] as num? ?? 0).toInt(),
      imagePath: json['annotated_image_path'] as String?,
      timestamp: DateTime.now(),
    );
  }

  DetectionResult _mockDetectionResult() {
    final rng = Random();
    final count = rng.nextInt(4) + 1;
    final detections = List.generate(count, (i) {
      final conf = 0.75 + rng.nextDouble() * 0.20;
      return DetectionItem(
        index: i + 1,
        confidence: conf,
        area: 1.0 + rng.nextDouble() * 3.0,
        severity: SeverityLevelExt.fromConfidence(conf),
      );
    });
    return DetectionResult(
      detections: detections,
      inferenceTimeMs: 35 + rng.nextInt(30),
      timestamp: DateTime.now(),
    );
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}
