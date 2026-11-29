import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";

abstract class NetworkInfo {
  Future<bool> get isConnected;

  Stream<InternetStatus> get onStatusChange;
}

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl(this._internetConnection);

  final InternetConnection _internetConnection;

  @override
  Future<bool> get isConnected => _internetConnection.hasInternetAccess;

  @override
  Stream<InternetStatus> get onStatusChange =>
      _internetConnection.onStatusChange;
}
