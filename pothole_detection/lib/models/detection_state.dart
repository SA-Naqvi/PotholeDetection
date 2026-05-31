import 'package:equatable/equatable.dart';
import 'anomaly.dart';

class DetectionResult extends Equatable {
  final List<DetectionItem> detections;
  final int inferenceTimeMs;
  final String? imagePath;
  final DateTime timestamp;

  const DetectionResult({
    required this.detections,
    required this.inferenceTimeMs,
    this.imagePath,
    required this.timestamp,
  });

  int get count => detections.length;

  double get avgConfidence {
    if (detections.isEmpty) return 0;
    return detections.map((d) => d.confidence).reduce((a, b) => a + b) /
        detections.length;
  }

  SeverityLevel get maxSeverity {
    if (detections.isEmpty) return SeverityLevel.low;
    if (detections.any((d) => d.severity == SeverityLevel.high)) {
      return SeverityLevel.high;
    }
    if (detections.any((d) => d.severity == SeverityLevel.medium)) {
      return SeverityLevel.medium;
    }
    return SeverityLevel.low;
  }

  @override
  List<Object?> get props => [detections, inferenceTimeMs, timestamp];
}

class DetectionItem extends Equatable {
  final int index;
  final double confidence;
  final double area;
  final SeverityLevel severity;
  final List<double>? bbox;

  const DetectionItem({
    required this.index,
    required this.confidence,
    required this.area,
    required this.severity,
    this.bbox,
  });

  @override
  List<Object?> get props => [index, confidence, area];
}

enum InferenceStatus { idle, loading, success, error }

class DetectionState extends Equatable {
  final InferenceStatus status;
  final DetectionResult? result;
  final String? errorMessage;
  final String? currentImagePath;

  const DetectionState({
    this.status = InferenceStatus.idle,
    this.result,
    this.errorMessage,
    this.currentImagePath,
  });

  bool get isLoading => status == InferenceStatus.loading;
  bool get hasResult => status == InferenceStatus.success && result != null;
  bool get hasError => status == InferenceStatus.error;

  DetectionState copyWith({
    InferenceStatus? status,
    DetectionResult? result,
    String? errorMessage,
    String? currentImagePath,
  }) {
    return DetectionState(
      status: status ?? this.status,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      currentImagePath: currentImagePath ?? this.currentImagePath,
    );
  }

  @override
  List<Object?> get props => [status, result, errorMessage, currentImagePath];
}
