/// Network connectivity checker.
/// Used by repositories to decide between remote and local data sources.
class NetworkInfo {
  /// Check if the device has internet connectivity.
  /// In mock mode, this always returns true.
  Future<bool> get isConnected async {
    // In a production app, use connectivity_plus package:
    // final result = await Connectivity().checkConnectivity();
    // return result != ConnectivityResult.none;
    return true; // Mock: always connected
  }
}
