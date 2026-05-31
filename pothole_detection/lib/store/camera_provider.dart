import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CameraStatus { uninitialized, initializing, ready, streaming, error }

class CameraState {
  final CameraStatus status;
  final CameraController? controller;
  final List<CameraDescription> cameras;
  final String? errorMessage;

  const CameraState({
    this.status = CameraStatus.uninitialized,
    this.controller,
    this.cameras = const [],
    this.errorMessage,
  });

  bool get isReady => status == CameraStatus.ready || status == CameraStatus.streaming;
  bool get isStreaming => status == CameraStatus.streaming;
  bool get isInitializing => status == CameraStatus.initializing;

  CameraState copyWith({
    CameraStatus? status,
    CameraController? controller,
    List<CameraDescription>? cameras,
    String? errorMessage,
  }) {
    return CameraState(
      status: status ?? this.status,
      controller: controller ?? this.controller,
      cameras: cameras ?? this.cameras,
      errorMessage: errorMessage,
    );
  }
}

class CameraNotifier extends StateNotifier<CameraState> {
  CameraNotifier() : super(const CameraState());

  Future<void> initialize() async {
    state = state.copyWith(status: CameraStatus.initializing);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        state = state.copyWith(
          status: CameraStatus.error,
          errorMessage: 'No cameras found on this device.',
        );
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      state = state.copyWith(
        status: CameraStatus.ready,
        controller: controller,
        cameras: cameras,
      );
    } catch (e) {
      state = state.copyWith(
        status: CameraStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> startStream() async {
    if (!state.isReady) await initialize();
    if (state.controller == null) return;
    state = state.copyWith(status: CameraStatus.streaming);
  }

  Future<void> stopStream() async {
    if (!state.isStreaming) return;
    state = state.copyWith(status: CameraStatus.ready);
  }

  Future<String?> capturePhoto() async {
    final controller = state.controller;
    if (controller == null || !state.isReady) return null;
    try {
      final file = await controller.takePicture();
      return file.path;
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    state.controller?.dispose();
    super.dispose();
  }
}

final cameraProvider =
    StateNotifierProvider<CameraNotifier, CameraState>((ref) {
  return CameraNotifier();
});
