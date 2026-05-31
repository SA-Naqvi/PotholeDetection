import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/detection_state.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class DetectionNotifier extends StateNotifier<DetectionState> {
  final ApiService _api;

  DetectionNotifier(this._api) : super(const DetectionState());

  Future<void> runDetection({
    required String imagePath,
    required double confidence,
    required double iouThreshold,
    String modelId = 'yolov8',
  }) async {
    state = state.copyWith(
      status: InferenceStatus.loading,
      currentImagePath: imagePath,
    );

    try {
      final result = await _api.runInference(
        imagePath: imagePath,
        confidence: confidence,
        iouThreshold: iouThreshold,
        modelId: modelId,
      );
      state = state.copyWith(
        status: InferenceStatus.success,
        result: result,
      );
    } catch (e) {
      state = state.copyWith(
        status: InferenceStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const DetectionState();
  }

  void setImagePath(String path) {
    state = state.copyWith(currentImagePath: path);
  }
}

final detectionProvider =
    StateNotifierProvider<DetectionNotifier, DetectionState>(
  (ref) => DetectionNotifier(ref.watch(apiServiceProvider)),
);
