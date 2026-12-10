import 'dart:convert';
import 'dart:typed_data';

import 'package:aes_encryption_client/aes_encryption_client.dart';
import 'package:encryption_client/encryption_client.dart';
import 'package:test/test.dart';

void main() {
  group('AesEncryptionClient', () {
    late AesEncryptionClient encryptionClient;

    const passphrase = 'correct-horse-battery-staple';

    setUp(() {
      encryptionClient = AesEncryptionClient(
        keyDerivationIterations: 1000,
      );
    });

    test('encrypts and decrypts the original bytes', () async {
      final original = Uint8List.fromList(
        utf8.encode(
          '{"format_version":1,"collections":{"users":[]}}',
        ),
      );

      final encrypted = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      final decrypted = await encryptionClient.decrypt(
        encryptedData: encrypted,
        passphrase: passphrase,
      );

      expect(decrypted, orderedEquals(original));
    });

    test('uses a different salt for every encryption', () async {
      final original = Uint8List.fromList(
        utf8.encode('backup payload'),
      );

      final first = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      final second = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      expect(first.salt, isNot(orderedEquals(second.salt)));
    });

    test('uses a different nonce for every encryption', () async {
      final original = Uint8List.fromList(
        utf8.encode('backup payload'),
      );

      final first = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      final second = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      expect(first.nonce, isNot(orderedEquals(second.nonce)));
    });

    test('produces different cipher text for identical data', () async {
      final original = Uint8List.fromList(
        utf8.encode('backup payload'),
      );

      final first = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      final second = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      expect(
        first.cipherText,
        isNot(orderedEquals(second.cipherText)),
      );
    });

    test('serializes and deserializes encrypted data', () async {
      final original = Uint8List.fromList(
        utf8.encode('backup payload'),
      );

      final encrypted = await encryptionClient.encrypt(
        clearText: original,
        passphrase: passphrase,
      );

      final serialized = encrypted.toBytes();
      final restored = EncryptedData.fromBytes(serialized);

      expect(restored.formatVersion, encrypted.formatVersion);
      expect(restored.algorithm, encrypted.algorithm);
      expect(
        restored.keyDerivationAlgorithm,
        encrypted.keyDerivationAlgorithm,
      );
      expect(
        restored.keyDerivationIterations,
        encrypted.keyDerivationIterations,
      );
      expect(restored.salt, orderedEquals(encrypted.salt));
      expect(restored.nonce, orderedEquals(encrypted.nonce));
      expect(
        restored.cipherText,
        orderedEquals(encrypted.cipherText),
      );
      expect(
        restored.authenticationTag,
        orderedEquals(encrypted.authenticationTag),
      );
    });

    test('rejects an incorrect passphrase', () async {
      final encrypted = await encryptionClient.encrypt(
        clearText: Uint8List.fromList(
          utf8.encode('backup payload'),
        ),
        passphrase: passphrase,
      );

      expect(
        () => encryptionClient.decrypt(
          encryptedData: encrypted,
          passphrase: 'this-is-the-wrong-passphrase',
        ),
        throwsA(
          isA<EncryptedDataAuthenticationFailure>(),
        ),
      );
    });

    test('rejects modified cipher text', () async {
      final encrypted = await encryptionClient.encrypt(
        clearText: Uint8List.fromList(
          utf8.encode('backup payload'),
        ),
        passphrase: passphrase,
      );

      final modifiedCipherText = Uint8List.fromList(
        encrypted.cipherText,
      );

      modifiedCipherText[0] ^= 1;

      final modified = EncryptedData(
        formatVersion: encrypted.formatVersion,
        algorithm: encrypted.algorithm,
        keyDerivationAlgorithm:
            encrypted.keyDerivationAlgorithm,
        keyDerivationIterations:
            encrypted.keyDerivationIterations,
        salt: encrypted.salt,
        nonce: encrypted.nonce,
        cipherText: modifiedCipherText,
        authenticationTag: encrypted.authenticationTag,
      );

      expect(
        () => encryptionClient.decrypt(
          encryptedData: modified,
          passphrase: passphrase,
        ),
        throwsA(
          isA<EncryptedDataAuthenticationFailure>(),
        ),
      );
    });

    test('rejects modified authentication tag', () async {
      final encrypted = await encryptionClient.encrypt(
        clearText: Uint8List.fromList(
          utf8.encode('backup payload'),
        ),
        passphrase: passphrase,
      );

      final modifiedTag = Uint8List.fromList(
        encrypted.authenticationTag,
      );

      modifiedTag[0] ^= 1;

      final modified = EncryptedData(
        formatVersion: encrypted.formatVersion,
        algorithm: encrypted.algorithm,
        keyDerivationAlgorithm:
            encrypted.keyDerivationAlgorithm,
        keyDerivationIterations:
            encrypted.keyDerivationIterations,
        salt: encrypted.salt,
        nonce: encrypted.nonce,
        cipherText: encrypted.cipherText,
        authenticationTag: modifiedTag,
      );

      expect(
        () => encryptionClient.decrypt(
          encryptedData: modified,
          passphrase: passphrase,
        ),
        throwsA(
          isA<EncryptedDataAuthenticationFailure>(),
        ),
      );
    });

    test('rejects an empty passphrase', () {
      expect(
        () => encryptionClient.encrypt(
          clearText: Uint8List(0),
          passphrase: '',
        ),
        throwsA(
          isA<InvalidEncryptionInputFailure>(),
        ),
      );
    });

    test('rejects an unsupported encrypted format', () async {
      final encrypted = await encryptionClient.encrypt(
        clearText: Uint8List.fromList(
          utf8.encode('backup payload'),
        ),
        passphrase: passphrase,
      );

      final unsupported = EncryptedData(
        formatVersion: 999,
        algorithm: encrypted.algorithm,
        keyDerivationAlgorithm:
            encrypted.keyDerivationAlgorithm,
        keyDerivationIterations:
            encrypted.keyDerivationIterations,
        salt: encrypted.salt,
        nonce: encrypted.nonce,
        cipherText: encrypted.cipherText,
        authenticationTag: encrypted.authenticationTag,
      );

      expect(
        () => encryptionClient.decrypt(
          encryptedData: unsupported,
          passphrase: passphrase,
        ),
        throwsA(
          isA<UnsupportedEncryptedDataFailure>(),
        ),
      );
    });
  });
}