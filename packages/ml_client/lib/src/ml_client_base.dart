import 'package:equatable/equatable.dart';

abstract class MlFailure with EquatableMixin implements Exception {
  const MlFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class TextRecognitionFailure extends MlFailure {
  const TextRecognitionFailure(super.error);
}

class ImageLabelingFailure extends MlFailure {
  const ImageLabelingFailure(super.error);
}

class UnsupportedPlatformFailure extends MlFailure {
  const UnsupportedPlatformFailure(super.error);
}

/// {@template ml_client}
/// A generic interface for on-device machine learning operations.
/// Takes standard image file paths and returns pure Dart primitives.
/// {@endtemplate}
abstract class MachineLearningClient {
  /// Extracts all readable text from an image located at [imagePath].
  /// Returns a single concatenated String of the recognized text.
  Future<String> extractTextFromImage(String imagePath);

  /// Analyzes an image at [imagePath] and returns a list of labels/tags
  /// (e.g., ['Coffee', 'Mug', 'Table']) with a confidence threshold above [confidenceThreshold].
  Future<List<String>> labelImage({
    required String imagePath,
    double confidenceThreshold = 0.7,
  });

  /// Disposes of any background ML models to free up device memory.
  void dispose();
}
