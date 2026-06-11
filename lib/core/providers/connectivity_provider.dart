import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Helper to check if connectivity result indicates no connection
bool _hasConnection(dynamic result) {
  if (result is List<ConnectivityResult>) {
    // connectivity_plus v6+ returns List<ConnectivityResult>
    return !result.contains(ConnectivityResult.none) && result.isNotEmpty;
  } else if (result is ConnectivityResult) {
    // Older versions return single ConnectivityResult
    return result != ConnectivityResult.none;
  }
  return false;
}

/// Provider that returns a stream of connectivity status (true = connected)
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();

  // Initial check - handle both List and single result types
  final result = await connectivity.checkConnectivity();
  yield _hasConnection(result);

  // Listen to stream - handle both List and single result types
  await for (final results in connectivity.onConnectivityChanged) {
    yield _hasConnection(results);
  }
});
