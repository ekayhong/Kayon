library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:signalr_core/signalr_core.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/services/local_notifications_service.dart';
import '../../data/models/app_notification_model.dart';

class NotificationRealtimeService {
  NotificationRealtimeService._();

  static const List<int> _reconnectDelays = [0, 2000, 5000, 10000, 30000];
  static const List<int> _startRetryDelays = [0, 1500, 4000];

  // Déconnexion SignalR après 10 min d'inactivité — évite de maintenir
  // le Container App actif inutilement (scale-to-zero Azure)
  static const Duration _inactivityTimeout = Duration(minutes: 10);

  static final NotificationRealtimeService instance =
      NotificationRealtimeService._();

  HubConnection? _hubConnection;
  Future<void>? _connectOperation;
  Timer? _inactivityTimer;

  final StreamController<AppNotification> _notificationController =
      StreamController<AppNotification>.broadcast();

  Stream<AppNotification> get notificationStream =>
      _notificationController.stream;

  bool get isConnected => _hubConnection?.state == HubConnectionState.connected;

  /// À appeler à chaque interaction utilisateur (tap, scroll, navigation).
  /// Réinitialise le timer d'inactivité et reconnecte SignalR si nécessaire.
  void resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_inactivityTimeout, _onInactivityTimeout);

    // Reconnexion transparente si le timer avait déjà déclenché la déconnexion
    if (!isConnected) {
      connect();
    }
  }

  Future<void> _onInactivityTimeout() async {
    debugPrint(
      '[SignalR] Inactivité détectée (${_inactivityTimeout.inMinutes} min) — déconnexion',
    );
    await disconnect();
  }

  /// Initialize and start the SignalR connection
  Future<void> connect() async {
    if (_hubConnection?.state == HubConnectionState.connected) {
      debugPrint('[SignalR] Already connected');
      return;
    }

    if (_connectOperation != null) {
      debugPrint('[SignalR] Connection already in progress');
      return _connectOperation!;
    }

    _connectOperation = _connectInternal();
    try {
      await _connectOperation!;
    } finally {
      _connectOperation = null;
    }
  }

  Future<void> _connectInternal() async {
    await _disposeExistingConnection();

    final initialToken = await TokenService.getAccessToken();
    if (initialToken == null || initialToken.isEmpty) {
      debugPrint('[SignalR] No access token, skipping connection');
      return;
    }

    debugPrint('[SignalR] API base URL: ${ApiConstants.baseUrl}');
    debugPrint('[SignalR] Connecting to ${ApiConstants.notificationsHubUrl}');

    Object? lastError;

    for (var attempt = 0; attempt < _startRetryDelays.length; attempt++) {
      final delayMs = _startRetryDelays[attempt];
      if (delayMs > 0) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }

      final latestToken = await TokenService.getAccessToken();
      if (latestToken == null || latestToken.isEmpty) {
        debugPrint('[SignalR] Access token missing before start attempt');
        return;
      }

      final connection = _buildConnection();
      _hubConnection = connection;

      try {
        await connection.start();
        debugPrint('[SignalR] ✅ Connected successfully');
        return;
      } catch (e) {
        lastError = e;
        debugPrint(
          '[SignalR] Start attempt ${attempt + 1}/${_startRetryDelays.length} failed: $e',
        );

        if (identical(_hubConnection, connection)) {
          _hubConnection = null;
        }
        await _safeStop(connection);

        if (!_isRetryableStartupError(e) ||
            attempt == _startRetryDelays.length - 1) {
          debugPrint('[SignalR] ❌ Error connecting: $e');
          return;
        }
      }
    }

    if (lastError != null) {
      debugPrint('[SignalR] ❌ Error connecting: $lastError');
    }
  }

  HubConnection _buildConnection() {
    final connection = HubConnectionBuilder()
        .withUrl(
          ApiConstants.notificationsHubUrl,
          HttpConnectionOptions(
            accessTokenFactory: () async {
              final token = await TokenService.getAccessToken();
              return token ?? '';
            },
            logging: (level, message) {
              // Ignore verbose transport chatter (send/receive frames, ping/pong).
              if (level == LogLevel.trace || level == LogLevel.debug) {
                return;
              }

              debugPrint('[SignalR] $level: $message');
            },
          ),
        )
        .withAutomaticReconnect(_reconnectDelays)
        .build();

    connection.onclose((error) {
      if (identical(_hubConnection, connection)) {
        _hubConnection = null;
      }
      debugPrint('[SignalR] Connection closed: $error');
    });

    connection.onreconnecting((error) {
      debugPrint('[SignalR] Reconnecting: $error');
    });

    connection.onreconnected((connectionId) {
      debugPrint('[SignalR] Reconnected with ID: $connectionId');
    });

    connection.on('notification', _handleNotification);

    return connection;
  }

  bool _isRetryableStartupError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('timeout') ||
        message.contains('socket closed') ||
        message.contains('handshake failed') ||
        message.contains('connection disconnected');
  }

  Future<void> _disposeExistingConnection() async {
    final existing = _hubConnection;
    if (existing == null) {
      return;
    }

    _hubConnection = null;
    await _safeStop(existing);
  }

  Future<void> _safeStop(HubConnection connection) async {
    try {
      if (connection.state != HubConnectionState.disconnected) {
        await connection.stop();
      }
    } catch (e) {
      debugPrint('[SignalR] Error while stopping stale connection: $e');
    }
  }

  void _handleNotification(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) {
      debugPrint('[SignalR] Received empty notification');
      return;
    }

    try {
      debugPrint('[SignalR] Received notification: $arguments');

      // The first argument should be the notification object
      final notificationData = arguments.first as Map<String, dynamic>?;
      if (notificationData == null) {
        debugPrint('[SignalR] Invalid notification data');
        return;
      }

      // Convert to AppNotification
      final notification = AppNotification.fromJson(notificationData);

      debugPrint('[SignalR] Notification parsed: ${notification.title}');

      // Add to stream for listeners
      _notificationController.add(notification);

      // Show local notification
      LocalNotificationsService.instance.show(
        title: notification.title,
        body: notification.message,
      );
    } catch (e) {
      debugPrint('[SignalR] Error handling notification: $e');
    }
  }

  /// Disconnect from the SignalR hub
  Future<void> disconnect() async {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;

    final pendingConnect = _connectOperation;
    if (pendingConnect != null) {
      try {
        await pendingConnect;
      } catch (_) {}
    }

    final connection = _hubConnection;
    if (connection == null) return;

    _hubConnection = null;
    await _safeStop(connection);
    debugPrint('[SignalR] Disconnected');
  }

  /// Reconnect to the SignalR hub (useful after login)
  Future<void> reconnect() async {
    await disconnect();
    await connect();
  }

  void dispose() {
    disconnect();
    _notificationController.close();
  }
}
