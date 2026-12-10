import 'package:equatable/equatable.dart';

abstract class NetworkClientFailure with EquatableMixin implements Exception {
  const NetworkClientFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class CheckConnectivityFailure extends NetworkClientFailure {
  const CheckConnectivityFailure(super.error);
}

class ConnectivityStreamFailure extends NetworkClientFailure {
  const ConnectivityStreamFailure(super.error);
}