import 'dart:typed_data';

import 'package:encryption_client/src/encrypted_data.dart';

/// {@template encryption_client}
/// Encrypts and decrypts byte payloads using a user-provided passphrase.
/// {@endtemplate}
abstract interface class EncryptionClient {
  /// Encrypts [clearText] using a key derived from [passphrase].
  ///
  /// The returned [EncryptedData] contains the salt, nonce, cipher text,
  /// authentication tag, and algorithm metadata required for decryption.
  Future<EncryptedData> encrypt({
    required Uint8List clearText,
    required String passphrase,
  });

  /// Decrypts [encryptedData] using [passphrase].
  ///
  /// Throws an authentication failure when the encrypted payload has been
  /// modified or when the passphrase does not produce the correct key.
  Future<Uint8List> decrypt({
    required EncryptedData encryptedData,
    required String passphrase,
  });
}