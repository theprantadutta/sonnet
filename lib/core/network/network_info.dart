import 'dart:io';

/// Checks network connectivity status.
abstract class NetworkInfo {
  /// Returns true if device has internet connectivity.
  Future<bool> get isConnected;
}

/// Implementation of [NetworkInfo] that checks actual network connectivity.
class NetworkInfoImpl implements NetworkInfo {
  @override
  Future<bool> get isConnected async {
    try {
      // Try to look up a reliable host
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}
