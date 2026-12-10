import 'dart:convert';
import 'dart:typed_data';

/// {@template encrypted_data}
/// A self-contained encrypted payload.
///
/// The salt and nonce are not secret. They are required to derive the same
/// encryption key and decrypt the payload later.
///
/// The authentication tag is used by AES-GCM to verify that the encrypted
/// payload has not been modified.
/// {@endtemplate}
final class EncryptedData {
  /// {@macro encrypted_data}
  const EncryptedData({
    required this.formatVersion,
    required this.algorithm,
    required this.keyDerivationAlgorithm,
    required this.keyDerivationIterations,
    required this.salt,
    required this.nonce,
    required this.cipherText,
    required this.authenticationTag,
  });

  /// Creates an [EncryptedData] instance from a JSON-compatible map.
  factory EncryptedData.fromJson(Map<String, dynamic> json) {
    final formatVersion = json['format_version'];
    final algorithm = json['algorithm'];
    final keyDerivationAlgorithm = json['key_derivation_algorithm'];
    final keyDerivationIterations = json['key_derivation_iterations'];
    final salt = json['salt'];
    final nonce = json['nonce'];
    final cipherText = json['cipher_text'];
    final authenticationTag = json['authentication_tag'];

    if (formatVersion is! int || formatVersion < 1) {
      throw const FormatException(
        'Encrypted data format_version must be a positive integer.',
      );
    }

    if (algorithm is! String || algorithm.trim().isEmpty) {
      throw const FormatException('Encrypted data algorithm is missing.');
    }

    if (keyDerivationAlgorithm is! String ||
        keyDerivationAlgorithm.trim().isEmpty) {
      throw const FormatException(
        'Encrypted data key derivation algorithm is missing.',
      );
    }

    if (keyDerivationIterations is! int || keyDerivationIterations <= 0) {
      throw const FormatException(
        'Encrypted data key derivation iterations are invalid.',
      );
    }

    if (salt is! String || salt.isEmpty) {
      throw const FormatException('Encrypted data salt is missing.');
    }

    if (nonce is! String || nonce.isEmpty) {
      throw const FormatException('Encrypted data nonce is missing.');
    }

    if (cipherText is! String) {
      throw const FormatException('Encrypted data cipher text is missing.');
    }

    if (authenticationTag is! String || authenticationTag.isEmpty) {
      throw const FormatException(
        'Encrypted data authentication tag is missing.',
      );
    }

    final decodedSalt = _decodeBase64(fieldName: 'salt', value: salt);

    final decodedNonce = _decodeBase64(fieldName: 'nonce', value: nonce);

    final decodedCipherText = _decodeBase64(
      fieldName: 'cipher_text',
      value: cipherText,
    );

    final decodedAuthenticationTag = _decodeBase64(
      fieldName: 'authentication_tag',
      value: authenticationTag,
    );

    if (decodedSalt.length < 16) {
      throw const FormatException('Encrypted data salt is too short.');
    }

    if (decodedNonce.length != 12) {
      throw const FormatException(
        'Encrypted data nonce must contain exactly 12 bytes.',
      );
    }

    if (decodedAuthenticationTag.length != 16) {
      throw const FormatException(
        'Encrypted data authentication tag must contain exactly 16 bytes.',
      );
    }

    return EncryptedData(
      formatVersion: formatVersion,
      algorithm: algorithm,
      keyDerivationAlgorithm: keyDerivationAlgorithm,
      keyDerivationIterations: keyDerivationIterations,
      salt: decodedSalt,
      nonce: decodedNonce,
      cipherText: decodedCipherText,
      authenticationTag: decodedAuthenticationTag,
    );
  }

  /// Creates an [EncryptedData] instance from UTF-8 encoded JSON bytes.
  factory EncryptedData.fromBytes(Uint8List bytes) {
    try {
      final decoded = utf8.decode(bytes, allowMalformed: false);

      final value = jsonDecode(decoded);

      if (value is! Map) {
        throw const FormatException(
          'Encrypted data root must be a JSON object.',
        );
      }

      return EncryptedData.fromJson(Map<String, dynamic>.from(value));
    } on FormatException {
      rethrow;
    } catch (error) {
      throw FormatException('Could not decode encrypted data: $error');
    }
  }

  /// The serialization format version.
  final int formatVersion;

  /// The authenticated encryption algorithm.
  final String algorithm;

  /// The algorithm used to derive the encryption key.
  final String keyDerivationAlgorithm;

  /// The number of key derivation iterations.
  final int keyDerivationIterations;

  /// The random key derivation salt.
  final Uint8List salt;

  /// The random AES-GCM nonce.
  final Uint8List nonce;

  /// The encrypted data.
  final Uint8List cipherText;

  /// The AES-GCM authentication tag.
  final Uint8List authenticationTag;

  /// Converts this encrypted payload into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'format_version': formatVersion,
      'algorithm': algorithm,
      'key_derivation_algorithm': keyDerivationAlgorithm,
      'key_derivation_iterations': keyDerivationIterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(nonce),
      'cipher_text': base64Encode(cipherText),
      'authentication_tag': base64Encode(authenticationTag),
    };
  }

  /// Serializes this encrypted payload into UTF-8 encoded JSON bytes.
  Uint8List toBytes() {
    final encoded = jsonEncode(toJson());
    return Uint8List.fromList(utf8.encode(encoded));
  }

  static Uint8List _decodeBase64({
    required String fieldName,
    required String value,
  }) {
    try {
      return Uint8List.fromList(base64Decode(value));
    } catch (error) {
      throw FormatException(
        'Encrypted data field "$fieldName" is not valid Base64.',
      );
    }
  }
}
