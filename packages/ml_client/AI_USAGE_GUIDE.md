# AI Usage Guide: Machine Learning Client

## Context
The `ml_client` package provides a generic, domain-agnostic interface for Edge AI (On-Device Machine Learning). It performs OCR (Text Extraction) and Image Labeling with zero cloud usage.

## Strict Architectural Rules for AI Agents

1. **No Domain Logic in Client:** The client only accepts `String imagePath` and returns raw strings/lists. Never add domain-specific parsing (like searching for a "Total Amount") to the Client.
2. **Repository Integration:** Repositories must inject `MachineLearningClient`, catch `MlFailure`, and throw a feature-specific failure.
3. **Parsing is the Repository's Job:** If building a `ReceiptRepository`, the repository should call `extractTextFromImage`, receive the raw text, and use Regex to extract the price/date.

## Standard Implementation Example

If instructed to build a feature that scans images, follow this exact pattern:

```dart
import 'package:equatable/equatable.dart';
import 'package:ml_client/ml_client.dart';

// 1. Feature Specific Failures
abstract class ScannerFailure with EquatableMixin implements Exception {
  const ScannerFailure(this.error);
  final Object error;
  @override
  List<Object> get props => [error];
}
class ScanReceiptFailure extends ScannerFailure {
  const ScanReceiptFailure(super.error);
}

// 2. Feature Specific Repository
class ReceiptRepository {
  ReceiptRepository({
    required MachineLearningClient mlClient,
  }) : _mlClient = mlClient;

  final MachineLearningClient _mlClient;

  Future<ReceiptModel> scanReceipt(String imagePath) async {
    try {
      // 1. Get raw text from the agnostic client
      final rawText = await _mlClient.extractTextFromImage(imagePath);
      
      // 2. Execute domain-specific parsing logic here
      final total = _extractTotalUsingRegex(rawText);
      final date = _extractDateUsingRegex(rawText);
      
      return ReceiptModel(total: total, date: date, rawText: rawText);
    } on MlFailure catch (error, stackTrace) {
      Error.throwWithStackTrace(ScanReceiptFailure(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ScanReceiptFailure(error), stackTrace);
    }
  }
}
