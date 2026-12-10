import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:encryption_client/encryption_client.dart';

/// {@template aes_encryption_client}
/// Encrypts backup data using AES-256-GCM and a passphrase-derived key.
///
/// A new random salt and nonce are generated for every encryption operation.
/// PBKDF2-HMAC-SHA256 derives a 256-bit AES key from the passphrase.
/// {@endtemplate}
final class AesEncryptionClient implements EncryptionClient {
  /// {@macro aes_encryption_client}
  AesEncryptionClient({
    int keyDerivationIterations = defaultKeyDerivationIterations,
    Random? secureRandom,
  }) : assert(
         keyDerivationIterations > 0,
         'keyDerivationIterations must be greater than zero.',
       ),
       _keyDerivationIterations = keyDerivationIterations,
       _secureRandom = secureRandom ?? Random.secure(),
       _cipher = AesGcm.with256bits();

  /// Current encrypted container format.
  static const int encryptedFormatVersion = 1;

  /// Algorithm name stored in the encrypted container.
  static const String encryptionAlgorithmName = 'AES-256-GCM';

  /// Key derivation algorithm stored in the encrypted container.
  static const String keyDerivationAlgorithmName =
      'PBKDF2-HMAC-SHA256';

  /// Number of PBKDF2 iterations used for newly encrypted backups.
  static const int defaultKeyDerivationIterations = 210000;

  /// Length of the random PBKDF2 salt.
  static const int saltLength = 16;

  /// Length of the AES-GCM nonce.
  static const int nonceLength = 12;

  final int _keyDerivationIterations;
  final Random _secureRandom;
  final AesGcm _cipher;

  @override
  Future<EncryptedData> encrypt({
    required Uint8List clearText,
    required String passphrase,
  }) async {
    try {
      _validatePassphrase(passphrase);

      final salt = _generateSecureRandomBytes(saltLength);

      final nonce = Uint8List.fromList(
        _cipher.newNonce(),
      );

      final keyDerivationAlgorithm = _createKeyDerivationAlgorithm(
        iterations: _keyDerivationIterations,
      );

      final secretKey = await _deriveKey(
        passphrase: passphrase,
        salt: salt,
        algorithm: keyDerivationAlgorithm,
      );

      final secretBox = await _cipher.encrypt(
        clearText,
        secretKey: secretKey,
        nonce: nonce,
      );

      return EncryptedData(
        formatVersion: encryptedFormatVersion,
        algorithm: encryptionAlgorithmName,
        keyDerivationAlgorithm: keyDerivationAlgorithmName,
        keyDerivationIterations: _keyDerivationIterations,
        salt: salt,
        nonce: Uint8List.fromList(secretBox.nonce),
        cipherText: Uint8List.fromList(secretBox.cipherText),
        authenticationTag: Uint8List.fromList(
          secretBox.mac.bytes,
        ),
      );
    } on InvalidEncryptionInputFailure {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        EncryptDataFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<Uint8List> decrypt({
    required EncryptedData encryptedData,
    required String passphrase,
  }) async {
    try {
      _validatePassphrase(passphrase);
      _validateEncryptedData(encryptedData);

      final keyDerivationAlgorithm = _createKeyDerivationAlgorithm(
        iterations: encryptedData.keyDerivationIterations,
      );

      final secretKey = await _deriveKey(
        passphrase: passphrase,
        salt: encryptedData.salt,
        algorithm: keyDerivationAlgorithm,
      );

      final secretBox = SecretBox(
        encryptedData.cipherText,
        nonce: encryptedData.nonce,
        mac: Mac(encryptedData.authenticationTag),
      );

      final clearText = await _cipher.decrypt(
        secretBox,
        secretKey: secretKey,
      );

      return Uint8List.fromList(clearText);
    } on InvalidEncryptionInputFailure {
      rethrow;
    } on UnsupportedEncryptedDataFailure {
      rethrow;
    } on SecretBoxAuthenticationError catch (error, stackTrace) {
      Error.throwWithStackTrace(
        EncryptedDataAuthenticationFailure(error),
        stackTrace,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        DecryptDataFailure(error),
        stackTrace,
      );
    }
  }

  Pbkdf2 _createKeyDerivationAlgorithm({
    required int iterations,
  }) {
    return Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
  }

  Future<SecretKey> _deriveKey({
    required String passphrase,
    required Uint8List salt,
    required Pbkdf2 algorithm,
  }) {
    return algorithm.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  Uint8List _generateSecureRandomBytes(int length) {
    if (length <= 0) {
      throw ArgumentError.value(
        length,
        'length',
        'The random byte length must be greater than zero.',
      );
    }

    return Uint8List.fromList(
      List<int>.generate(
        length,
        (_) => _secureRandom.nextInt(256),
        growable: false,
      ),
    );
  }

  void _validatePassphrase(String passphrase) {
    if (passphrase.trim().isEmpty) {
      throw const InvalidEncryptionInputFailure(
        FormatException(
          'The backup passphrase cannot be empty.',
        ),
      );
    }

    final passwordBytes = utf8.encode(passphrase);

    if (passwordBytes.length < 8) {
      throw const InvalidEncryptionInputFailure(
        FormatException(
          'The backup passphrase must contain at least 8 UTF-8 bytes.',
        ),
      );
    }

    if (passwordBytes.length > 1024) {
      throw const InvalidEncryptionInputFailure(
        FormatException(
          'The backup passphrase is too long.',
        ),
      );
    }
  }

  void _validateEncryptedData(
    EncryptedData encryptedData,
  ) {
    if (encryptedData.formatVersion != encryptedFormatVersion) {
      throw UnsupportedEncryptedDataFailure(
        FormatException(
          'Unsupported encrypted backup format version: '
          '${encryptedData.formatVersion}.',
        ),
      );
    }

    if (encryptedData.algorithm != encryptionAlgorithmName) {
      throw UnsupportedEncryptedDataFailure(
        FormatException(
          'Unsupported encryption algorithm: '
          '${encryptedData.algorithm}.',
        ),
      );
    }

    if (encryptedData.keyDerivationAlgorithm !=
        keyDerivationAlgorithmName) {
      throw UnsupportedEncryptedDataFailure(
        FormatException(
          'Unsupported key derivation algorithm: '
          '${encryptedData.keyDerivationAlgorithm}.',
        ),
      );
    }

    if (encryptedData.keyDerivationIterations <= 0) {
      throw const UnsupportedEncryptedDataFailure(
        FormatException(
          'The key derivation iteration count is invalid.',
        ),
      );
    }

    if (encryptedData.salt.length < saltLength) {
      throw const UnsupportedEncryptedDataFailure(
        FormatException(
          'The encryption salt is invalid.',
        ),
      );
    }

    if (encryptedData.nonce.length != nonceLength) {
      throw const UnsupportedEncryptedDataFailure(
        FormatException(
          'The AES-GCM nonce is invalid.',
        ),
      );
    }

    if (encryptedData.authenticationTag.length != 16) {
      throw const UnsupportedEncryptedDataFailure(
        FormatException(
          'The AES-GCM authentication tag is invalid.',
        ),
      );
    }
  }
}