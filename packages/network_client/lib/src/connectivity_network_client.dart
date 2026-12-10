import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_client/network_client.dart';

class ConnectivityNetworkClient implements NetworkClient {
  ConnectivityNetworkClient({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _hasConnection(List<ConnectivityResult> results) {
    // If the only result is 'none', we are offline.
    if (results.isEmpty) return false;
    if (results.length == 1 && results.first == ConnectivityResult.none) {
      return false;
    }
    return true;
  }

  @override
  Future<bool> get isConnected async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _hasConnection(results);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(CheckConnectivityFailure(error), stackTrace);
    }
  }

  @override
  Stream<bool> get onConnectivityChanged {
    try {
      return _connectivity.onConnectivityChanged
          .map(_hasConnection)
          .distinct() // Only emit when the boolean value actually changes
          .handleError((error, stackTrace) {
        Error.throwWithStackTrace(ConnectivityStreamFailure(error), stackTrace);
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ConnectivityStreamFailure(error), stackTrace);
    }
  }
}