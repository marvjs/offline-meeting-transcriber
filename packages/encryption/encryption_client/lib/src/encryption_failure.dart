import 'package:equatable/equatable.dart';

/// {@template encryption_failure}
/// Base failure for encryption operations.
/// {@endtemplate}
sealed class EncryptionFailure
    with EquatableMixin
    implements Exception {
  /// {@macro encryption_failure}
  const EncryptionFailure(this.error);

  /// The error that caused the operation to fail.
  final Object error;

  @override
  List<Object> get props => <Object>[error];

  @override
  String toString() {
    return '$runtimeType(error: $error)';
  }
}

/// Thrown when input supplied to the encryption client is invalid.
final class InvalidEncryptionInputFailure
    extends EncryptionFailure {
  /// Creates an invalid encryption input failure.
  const InvalidEncryptionInputFailure(super.error);
}

/// Thrown when encrypting data fails.
final class EncryptDataFailure extends EncryptionFailure {
  /// Creates an encryption failure.
  const EncryptDataFailure(super.error);
}

/// Thrown when decrypting data fails for an operational reason.
final class DecryptDataFailure extends EncryptionFailure {
  /// Creates a decryption failure.
  const DecryptDataFailure(super.error);
}

/// Thrown when the password is incorrect or the encrypted data was modified.
///
/// AES-GCM deliberately does not reveal which of these conditions caused the
/// authentication failure.
final class EncryptedDataAuthenticationFailure
    extends EncryptionFailure {
  /// Creates an authenticated decryption failure.
  const EncryptedDataAuthenticationFailure(super.error);
}

/// Thrown when the encrypted payload uses an unsupported format or algorithm.
final class UnsupportedEncryptedDataFailure
    extends EncryptionFailure {
  /// Creates an unsupported encrypted data failure.
  const UnsupportedEncryptedDataFailure(super.error);
}