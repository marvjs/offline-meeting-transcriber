import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:ml_client/ml_client.dart';

/// {@template google_ml_client}
/// An implementation of [MachineLearningClient] using Google ML Kit.
/// Processes everything locally on the edge with zero cloud communication.
/// {@endtemplate}
class GoogleMlClient implements MachineLearningClient {
  /// {@macro google_ml_client}
  GoogleMlClient() {
    if (!kIsWeb) {
      _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      _imageLabeler = ImageLabeler(options: ImageLabelerOptions());
    }
  }

  TextRecognizer? _textRecognizer;
  ImageLabeler? _imageLabeler;

  @override
  Future<String> extractTextFromImage(String imagePath) async {
    if (kIsWeb) {
      throw const UnsupportedPlatformFailure('ML Kit is not supported on Web.');
    }

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer!.processImage(inputImage);
      return recognizedText.text;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(TextRecognitionFailure(error), stackTrace);
    }
  }

  @override
  Future<List<String>> labelImage({
    required String imagePath,
    double confidenceThreshold = 0.7,
  }) async {
    if (kIsWeb) {
      throw const UnsupportedPlatformFailure('ML Kit is not supported on Web.');
    }

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final labels = await _imageLabeler!.processImage(inputImage);

      return labels
          .where((label) => label.confidence >= confidenceThreshold)
          .map((label) => label.label)
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ImageLabelingFailure(error), stackTrace);
    }
  }

  @override
  void dispose() {
    _textRecognizer?.close();
    _imageLabeler?.close();
  }
}
