import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:frontend/src/core/config/api_config.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/models/attendance_updated_event.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

/// Service responsible for real-time STOMP over WebSocket communication.
///
/// Features:
/// - Connects to authoritative Spring Boot STOMP endpoint (`/ws`).
/// - Passes JWT in STOMP CONNECT frame (`Authorization: Bearer <token>`).
/// - Never logs or exposes JWT tokens.
/// - Prevents duplicate subscriptions to the same topic.
/// - Restores all active subscriptions seamlessly upon automatic reconnection.
/// - Dispatches parsed [AttendanceUpdatedEvent] notifications to UI listeners.
/// - Integrates with Flutter [AppLifecycleState] for foreground resume recovery.
class WebSocketService {
  final TokenStorage _tokenStorage;
  final String _wsUrl;
  final bool _enabled;

  StompClient? _client;
  bool _isConnected = false;
  bool _isConnecting = false;

  final Set<String> _subscribedDestinations = <String>{};
  final Map<String, StompUnsubscribe> _activeUnsubscribes = <String, StompUnsubscribe>{};

  final StreamController<AttendanceUpdatedEvent> _attendanceEventController =
      StreamController<AttendanceUpdatedEvent>.broadcast();

  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  final StreamController<void> _reconnectController =
      StreamController<void>.broadcast();

  WebSocketService({
    TokenStorage? tokenStorage,
    String? wsUrl,
    bool? enabled,
  })  : _tokenStorage = tokenStorage ?? InMemoryTokenStorage(),
        _wsUrl = wsUrl ?? ApiConfig.wsUrl,
        _enabled = enabled ?? (WidgetsBinding.instance is WidgetsFlutterBinding);

  /// Stream of validated real-time attendance update events.
  Stream<AttendanceUpdatedEvent> get onAttendanceUpdated =>
      _attendanceEventController.stream;

  /// Stream emitting connection state changes (`true` = connected, `false` = disconnected).
  Stream<bool> get onConnectionStateChanged =>
      _connectionStateController.stream;

  /// Stream notifying when connection is restored after a network disconnect.
  Stream<void> get onReconnected => _reconnectController.stream;

  /// Whether the STOMP client is currently connected.
  bool get isConnected => _isConnected;

  /// Destinations currently tracked for active subscriptions.
  Set<String> get activeSubscriptions => Set<String>.unmodifiable(_subscribedDestinations);

  /// Initializes and activates the STOMP connection using the stored session token.
  Future<void> connect() async {
    if (!_enabled) {
      debugPrint('[WebSocket] Real socket connection skipped in test environment.');
      return;
    }

    if (_isConnected || _isConnecting) {
      return;
    }

    final token = await _tokenStorage.getToken();
    if (token == null || token.trim().isEmpty) {
      debugPrint('[WebSocket] Cannot connect: No session token available.');
      return;
    }

    _isConnecting = true;

    try {
      final config = StompConfig(
        url: _wsUrl,
        onConnect: _handleConnect,
        onDisconnect: _handleDisconnect,
        onStompError: (StompFrame frame) {
          debugPrint('[WebSocket] STOMP Protocol Error: ${frame.headers}');
        },
        onWebSocketError: (dynamic error) {
          debugPrint('[WebSocket] Network/WebSocket Error: $error');
          _setConnected(false);
        },
        onWebSocketDone: () {
          debugPrint('[WebSocket] WebSocket closed.');
          _setConnected(false);
        },
        stompConnectHeaders: {
          'Authorization': 'Bearer ${token.trim()}',
        },
        webSocketConnectHeaders: {
          'Authorization': 'Bearer ${token.trim()}',
        },
        reconnectDelay: const Duration(seconds: 5),
        connectionTimeout: const Duration(seconds: 10),
      );

      _client = StompClient(config: config);
      _client!.activate();
    } catch (e) {
      _isConnecting = false;
      debugPrint('[WebSocket] Activation failed: $e');
    }
  }

  void _handleConnect(StompFrame frame) {
    debugPrint('[WebSocket] Connected to STOMP broker.');
    _isConnecting = false;
    final bool wasReconnecting = !_isConnected && _subscribedDestinations.isNotEmpty;
    _setConnected(true);

    // Re-subscribe all tracked topics upon connection or reconnection
    _resubscribeAll();

    if (wasReconnecting) {
      debugPrint('[WebSocket] Connection recovered. Notifying listeners.');
      _reconnectController.add(null);
    }
  }

  void _handleDisconnect(StompFrame frame) {
    debugPrint('[WebSocket] Disconnected from STOMP broker.');
    _setConnected(false);
  }

  void _setConnected(bool connected) {
    if (_isConnected != connected) {
      _isConnected = connected;
      _isConnecting = false;
      _connectionStateController.add(connected);
    }
  }

  /// Subscribes to attendance updates for an authorized course offering.
  ///
  /// Prevents duplicate subscription calls for the same destination.
  void subscribeToCourseAttendance(int courseOfferingId) {
    if (courseOfferingId <= 0) return;
    final destination = '/topic/courses/$courseOfferingId/attendance';
    _registerSubscription(destination);
  }

  /// Subscribes to private attendance updates for the authenticated student.
  ///
  /// Prevents duplicate subscription calls for the same destination.
  void subscribeToStudentAttendance(int studentProfileId) {
    if (studentProfileId <= 0) return;
    final destination = '/topic/students/$studentProfileId/attendance';
    _registerSubscription(destination);
  }

  void _registerSubscription(String destination) {
    if (_subscribedDestinations.contains(destination)) {
      // Prevent duplicate subscriptions
      return;
    }

    _subscribedDestinations.add(destination);

    if (_isConnected && _client != null) {
      _subscribeDestination(destination);
    }
  }

  void _resubscribeAll() {
    _activeUnsubscribes.clear();
    for (final destination in _subscribedDestinations) {
      _subscribeDestination(destination);
    }
  }

  void _subscribeDestination(String destination) {
    if (_client == null || !_isConnected) return;

    try {
      final unsubscribeFn = _client!.subscribe(
        destination: destination,
        callback: (StompFrame frame) {
          _handleMessage(frame.body);
        },
      );
      _activeUnsubscribes[destination] = unsubscribeFn;
      debugPrint('[WebSocket] Subscribed to $destination');
    } catch (e) {
      debugPrint('[WebSocket] Failed to subscribe to $destination: $e');
    }
  }

  /// Unsubscribes from an authorized course offering topic.
  void unsubscribeFromCourseAttendance(int courseOfferingId) {
    final destination = '/topic/courses/$courseOfferingId/attendance';
    _removeSubscription(destination);
  }

  void _removeSubscription(String destination) {
    _subscribedDestinations.remove(destination);
    final unsubscribeFn = _activeUnsubscribes.remove(destination);
    if (unsubscribeFn != null) {
      try {
        unsubscribeFn();
        debugPrint('[WebSocket] Unsubscribed from $destination');
      } catch (_) {}
    }
  }

  /// Handles incoming STOMP message payloads defensively.
  @visibleForTesting
  void handleRawMessageForTesting(String? body) => _handleMessage(body);

  /// Simulates a successful broker connection for unit testing.
  @visibleForTesting
  void handleConnectForTesting([StompFrame? frame]) =>
      _handleConnect(frame ?? StompFrame(command: 'CONNECTED'));

  /// Simulates a broker disconnection for unit testing.
  @visibleForTesting
  void handleDisconnectForTesting([StompFrame? frame]) =>
      _handleDisconnect(frame ?? StompFrame(command: 'ERROR'));

  void _handleMessage(String? body) {
    if (body == null || body.trim().isEmpty) return;

    try {
      final dynamic decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final event = AttendanceUpdatedEvent.fromJson(decoded);
        _attendanceEventController.add(event);
      } else {
        debugPrint('[WebSocket] Received non-map JSON payload, ignoring.');
      }
    } catch (e) {
      // Defensive: malformed JSON must never crash the service or application
      debugPrint('[WebSocket] Malformed event payload received: $e');
    }
  }

  /// Handles app lifecycle state transitions.
  ///
  /// On [AppLifecycleState.resumed]:
  /// - Verifies connectivity.
  /// - If disconnected, triggers reconnection.
  /// - Fires reconnect signal so UI can fetch fresh state via REST.
  void handleAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[WebSocket] App resumed from background. Checking connection state...');
      if (!_isConnected && !_isConnecting) {
        connect();
      } else if (_isConnected) {
        // App resumed while connected; still trigger a refresh signal in case events
        // were dropped during pause/sleep
        _reconnectController.add(null);
      }
    }
  }

  /// Disconnects the STOMP client, cleans up subscriptions, and clears state.
  ///
  /// Call this on user sign-out to ensure no lingering connections remain.
  void disconnect() {
    debugPrint('[WebSocket] Disconnecting and cleaning up resources.');
    for (final unsubscribe in _activeUnsubscribes.values) {
      try {
        unsubscribe();
      } catch (_) {}
    }
    _activeUnsubscribes.clear();
    _subscribedDestinations.clear();

    if (_client != null) {
      try {
        _client!.deactivate();
      } catch (_) {}
      _client = null;
    }

    _setConnected(false);
  }

  /// Closes streams and permanently disposes the service.
  void dispose() {
    disconnect();
    _attendanceEventController.close();
    _connectionStateController.close();
    _reconnectController.close();
  }
}
