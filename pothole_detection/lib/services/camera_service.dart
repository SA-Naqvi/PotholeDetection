import 'dart:async';
import 'package:camera/camera.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  CameraController? get controller => _controller;

  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      _cameras = await availableCameras();
      return _cameras;
    } catch (_) {
      return [];
    }
  }

  Future<bool> initialize({int cameraIndex = 0}) async {
    try {
      if (_cameras.isEmpty) {
        await getAvailableCameras();
      }
      if (_cameras.isEmpty) return false;

      final camera = _cameras[cameraIndex < _cameras.length ? cameraIndex : 0];
      _controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;
      return true;
    } catch (_) {
      _isInitialized = false;
      return false;
    }
  }

  Future<String?> captureImage() async {
    if (_controller == null || !_isInitialized) return null;
    try {
      final file = await _controller!.takePicture();
      return file.path;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}
