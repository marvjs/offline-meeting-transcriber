import 'package:equatable/equatable.dart';

abstract class DeepLinkFailure with EquatableMixin implements Exception {
  const DeepLinkFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class FetchInitialLinkFailure extends DeepLinkFailure {
  const FetchInitialLinkFailure(super.error);
}

class DeepLinkStreamFailure extends DeepLinkFailure {
  const DeepLinkStreamFailure(super.error);
}