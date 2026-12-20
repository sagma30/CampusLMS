import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Centralized configuration for API endpoints.
/// 
/// In Android emulator, 10.0.2.2 routes to the host machine (Windows) localhost.
/// In standard local environments (Web, desktop, unit tests), localhost is used.
/// Can be overridden at build/runtime with --dart-define=API_BASE_URL=...
class ApiConfig {
  static const String androidEmulatorHost = '10.0.2.2';
  static const String localhost = 'localhost';
  static const int port = 8080;

  static String get baseUrl {
    const String overrideUrl = String.fromEnvironment('API_BASE_URL');
    if (overrideUrl.isNotEmpty) {
      return overrideUrl;
    }

    if (kIsWeb) {
      return 'http://$localhost:$port/api';
    }

    try {
      if (Platform.isAndroid) {
        return 'http://$androidEmulatorHost:$port/api';
      }
    } catch (_) {
      // In web or environments where Platform throws UnsupportedError
    }

    return 'http://$localhost:$port/api';
  }

  /// Centralized WebSocket STOMP endpoint URL (/ws).
  ///
  /// - Android emulator: ws://10.0.2.2:8080/ws
  /// - Web / Localhost / Desktop: ws://localhost:8080/ws
  /// - Can be overridden via --dart-define=API_WS_URL=... or derived dynamically from API_BASE_URL.
  static String get wsUrl {
    const String overrideWsUrl = String.fromEnvironment('API_WS_URL');
    if (overrideWsUrl.isNotEmpty) {
      return overrideWsUrl;
    }

    const String overrideApiUrl = String.fromEnvironment('API_BASE_URL');
    if (overrideApiUrl.isNotEmpty) {
      if (overrideApiUrl.startsWith('https://')) {
        return overrideApiUrl
            .replaceFirst('https://', 'wss://')
            .replaceAll(RegExp(r'/api/?$'), '/ws');
      } else if (overrideApiUrl.startsWith('http://')) {
        return overrideApiUrl
            .replaceFirst('http://', 'ws://')
            .replaceAll(RegExp(r'/api/?$'), '/ws');
      }
    }

    if (kIsWeb) {
      return 'ws://$localhost:$port/ws';
    }

    try {
      if (Platform.isAndroid) {
        return 'ws://$androidEmulatorHost:$port/ws';
      }
    } catch (_) {
      // In web or testing environments
    }

    return 'ws://$localhost:$port/ws';
  }
}
