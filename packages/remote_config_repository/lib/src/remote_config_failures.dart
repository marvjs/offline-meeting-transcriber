import 'package:equatable/equatable.dart';

abstract class RemoteConfigFailure with EquatableMixin implements Exception {
  const RemoteConfigFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class FetchRemoteConfigFailure extends RemoteConfigFailure {
  const FetchRemoteConfigFailure(super.error);
}