import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/logger.dart';

/// Connectivity service to monitor network status
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  StreamController<bool>? _connectionController;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isConnected = true;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    _connectionController = StreamController<bool>.broadcast();

    // Check initial connectivity
    final result = await _connectivity.checkConnectivity();
    _isConnected = _isConnectedResult(result);

    // Listen to connectivity changes
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final connected = _isConnectedResult(results);
      if (connected != _isConnected) {
        _isConnected = connected;
        _connectionController?.add(_isConnected);
        if (_isConnected) {
          Logger.success('Internet connected');
        } else {
          Logger.warning('Internet disconnected');
        }
      }
    });

    Logger.success('Connectivity service initialized');
  }

  /// Check if connectivity result indicates connection
  bool _isConnectedResult(List<ConnectivityResult> results) {
    return results.any((result) =>
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet);
  }

  /// Get current connection status
  bool get isConnected => _isConnected;

  /// Stream of connection status changes
  Stream<bool> get connectionStream => _connectionController!.stream;

  /// Check connectivity status
  Future<bool> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _isConnected = _isConnectedResult(result);
    return _isConnected;
  }

  /// Get detailed connectivity result
  Future<List<ConnectivityResult>> getConnectivityResult() async {
    return await _connectivity.checkConnectivity();
  }

  /// Dispose resources
  void dispose() {
    _subscription?.cancel();
    _connectionController?.close();
  }
}

/// Provider for connectivity service
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Provider for initialized connectivity service
final initializedConnectivityProvider =
    FutureProvider<ConnectivityService>((ref) async {
  final service = ref.read(connectivityServiceProvider);
  await service.initialize();
  return service;
});

/// Provider for current connection status
final connectionStatusProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.connectionStream;
});

/// Provider for checking if connected
final isConnectedProvider = Provider<bool>((ref) {
  final connectionAsync = ref.watch(connectionStatusProvider);
  return connectionAsync.when(
    data: (connected) => connected,
    loading: () => true, // Assume connected while loading
    error: (_, __) => false,
  );
});
