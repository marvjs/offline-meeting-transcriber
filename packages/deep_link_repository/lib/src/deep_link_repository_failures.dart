import 'package:equatable/equatable.dart';

abstract class DeepLinkRepositoryFailure with EquatableMixin implements Exception {
  const DeepLinkRepositoryFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class HandleDeepLinkFailure extends DeepLinkRepositoryFailure {
  const HandleDeepLinkFailure(super.error);
}