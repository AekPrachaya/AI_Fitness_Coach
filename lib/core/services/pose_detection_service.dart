import 'dart:io';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';

class PoseDetectionService {
  final _detector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );
  bool _isBusy = false;

  /// Logs detection throughput every few seconds when the app is built with
  /// `--dart-define=POSE_STATS=true`; compiled out otherwise. Run it in
  /// release mode on the phone — debug-mode JIT is several times slower and
  /// says nothing about what users get.
  ///
  /// Release builds on iOS send nothing back to `flutter run`, so each line is
  /// also appended to `Documents/pose_stats.log` in the app's container, which
  /// `xcrun devicectl device copy from` can pull off the phone.
  static const _logStats = bool.fromEnvironment('POSE_STATS');
  static const _statsEvery = Duration(seconds: 5);
  final _window = Stopwatch();
  int _detected = 0;
  int _dropped = 0;
  int _detectMicros = 0;

  /// Converts [image] to InputImage and runs pose detection.
  /// Returns null if busy or conversion fails.
  Future<List<Pose>?> processFrame(
    CameraImage image,
    CameraDescription camera,
  ) async {
    // google_mlkit_pose_detection wraps the native Android/iOS SDKs only —
    // there is no web plugin implementation to call into.
    if (kIsWeb) return null;
    if (_isBusy) {
      if (_logStats) _dropped++;
      return null;
    }
    _isBusy = true;
    final started = _logStats ? DateTime.now() : null;
    try {
      final inputImage = _toInputImage(image, camera);
      if (inputImage == null) return null;
      final poses = await _detector.processImage(inputImage);
      if (started != null) _recordFrame(DateTime.now().difference(started));
      return poses;
    } catch (e) {
      debugPrint('PoseDetectionService error: $e');
      return null;
    } finally {
      _isBusy = false;
    }
  }

  void _recordFrame(Duration took) {
    if (!_window.isRunning) _window.start();
    _detected++;
    _detectMicros += took.inMicroseconds;
    if (_window.elapsed < _statsEvery) return;

    final seconds = _window.elapsedMicroseconds / 1e6;
    final line =
        'PoseStats: ${(_detected / seconds).toStringAsFixed(1)} fps detected, '
        '${((_detected + _dropped) / seconds).toStringAsFixed(1)} fps from camera, '
        '${(_detectMicros / _detected / 1000).toStringAsFixed(1)} ms per frame, '
        '$_dropped dropped while busy';
    debugPrint(line);
    _appendStats('${DateTime.now().toIso8601String()} $line\n');
    _window.reset();
    _detected = 0;
    _dropped = 0;
    _detectMicros = 0;
  }

  Future<void> _appendStats(String line) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      await File('${dir.path}/pose_stats.log')
          .writeAsString(line, mode: FileMode.append);
    } catch (e) {
      debugPrint('PoseStats: log not written — $e');
    }
  }

  InputImage? _toInputImage(CameraImage image, CameraDescription camera) {
    // iOS BGRA8888 stream delivers images already in portrait orientation
    // (height > width), so no rotation is needed — passing rotation90deg
    // would double-rotate the coordinates.
    final rotation =
        (defaultTargetPlatform == TargetPlatform.iOS &&
                image.height > image.width)
            ? InputImageRotation.rotation0deg
            : _inputRotation(camera.sensorOrientation);

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final plane = image.planes[0];
      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.bgra8888,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    }

    // Android: concatenate YUV planes
    if (defaultTargetPlatform == TargetPlatform.android) {
      final bytes = _concatenatePlanes(image.planes);
      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.yuv_420_888,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );
    }

    return null;
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final buffer = WriteBuffer();
    for (final plane in planes) {
      buffer.putUint8List(plane.bytes);
    }
    return buffer.done().buffer.asUint8List();
  }

  InputImageRotation _inputRotation(int sensorOrientation) =>
      switch (sensorOrientation) {
        90 => InputImageRotation.rotation90deg,
        180 => InputImageRotation.rotation180deg,
        270 => InputImageRotation.rotation270deg,
        _ => InputImageRotation.rotation0deg,
      };

  void dispose() => _detector.close();
}
