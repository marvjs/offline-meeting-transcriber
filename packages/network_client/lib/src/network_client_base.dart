/// {@template network_client}
/// A generic interface to monitor internet connectivity.
/// {@endtemplate}
abstract class NetworkClient {
  /// Checks the current connectivity status. Returns true if connected.
  Future<bool> get isConnected;

  /// A stream that emits true when connected, and false when disconnected.
  Stream<bool> get onConnectivityChanged;
}