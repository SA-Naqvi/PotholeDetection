import 'dart:math';
import '../models/detection_state.dart';
import '../models/anomaly.dart';

/// Stub for on-device model inference (TFLite / ONNX).
/// Replace the _runOnDevice method body with real model calls when a
/// packaged model asset is available.
class DetectorService {
  static final DetectorService _instance = DetectorService._internal();
  factory DetectorService() => _instance;
  DetectorService._internal();

  bool _modelLoaded = false;

  Future<bool> loadModel({String assetPath = 'assets/models/yolo11n.tflite'}) async {
    // TODO: replace with actual tflite_flutter / onnxruntime load call
    await Future.delayed(const Duration(milliseconds: 200));
    _modelLoaded = true;
    return _modelLoaded;
  }

  Future<DetectionResult> runInference({
    required String imagePath,
    required double confidenceThreshold,
    required double iouThreshold,
  }) async {
    if (!_modelLoaded) {
      await loadModel();
    }
    // When a real model is wired up, replace this with actual inference.
    return _mockResult(confidenceThreshold);
  }

  DetectionResult _mockResult(double minConf) {
    final rng = Random();
    final count = rng.nextInt(4) + 1;
    final detections = List.generate(count, (i) {
      final conf = minConf + rng.nextDouble() * (0.95 - minConf);
      return DetectionItem(
        index: i + 1,
        confidence: conf,
        area: 1.0 + rng.nextDouble() * 4.0,
        severity: SeverityLevelExt.fromConfidence(conf),
        bbox: [
          rng.nextDouble() * 0.5,
          rng.nextDouble() * 0.5,
          0.1 + rng.nextDouble() * 0.3,
          0.1 + rng.nextDouble() * 0.3,
        ],
      );
    });
    return DetectionResult(
      detections: detections,
      inferenceTimeMs: 30 + rng.nextInt(30),
      timestamp: DateTime.now(),
    );
  }

  void dispose() {
    _modelLoaded = false;
  }
}
