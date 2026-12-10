import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:network_client/network_client.dart';

abstract class NetworkRepositoryFailure with EquatableMixin implements Exception {
  const NetworkRepositoryFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class NetworkMonitorFailure extends NetworkRepositoryFailure {
  const NetworkMonitorFailure(super.error);
}



class NetworkRepository {
  NetworkRepository({
    required NetworkClient networkClient,
  }) : _networkClient = networkClient;

  final NetworkClient _networkClient;

  Future<bool> get isOnline async {
    try {
      return await _networkClient.isConnected;
    } on NetworkClientFailure catch (error, stackTrace) {
      Error.throwWithStackTrace(NetworkMonitorFailure(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(NetworkMonitorFailure(error), stackTrace);
    }
  }

  Stream<bool> get isOnlineStream {
    return _networkClient.onConnectivityChanged.handleError((error, stackTrace) {
      if (error is NetworkClientFailure) {
        Error.throwWithStackTrace(NetworkMonitorFailure(error), stackTrace);
      } else {
        Error.throwWithStackTrace(NetworkMonitorFailure(error), stackTrace);
      }
    });
  }
}