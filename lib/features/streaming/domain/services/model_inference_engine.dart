import 'dart:typed_data';

/// Abstract contract for edge AI and ML inference engines (Task 3.4 & FR-05).
/// Enables plug-and-play integration with LiteRT / TensorFlow Lite without coupling domain logic.
abstract class IModelInferenceEngine {
  /// Initializes model weights and runtime delegates (GPU/NNAPI/CPU).
  Future<void> initialize({String? modelPath});

  /// Executes inference on an image buffer and returns detection confidence and bounding boxes.
  Future<Map<String, dynamic>> runInference({
    required Uint8List imageBytes,
    required int width,
    required int height,
  });

  /// Releases ML runtime memory.
  Future<void> dispose();
}
