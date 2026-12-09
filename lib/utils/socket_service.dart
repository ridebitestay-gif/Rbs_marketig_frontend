import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'api_constants.dart';

class SocketCallEvent {
  const SocketCallEvent({
    this.campaignId,
    required this.attemptId,
    this.dtmfDigit,
    required this.eventType,
    this.isLiveEvent = false,
  });

  final String? campaignId;
  final String attemptId;
  final String? dtmfDigit;
  final String eventType;
  final bool isLiveEvent;

  factory SocketCallEvent.fromJson(
    Map<String, dynamic> json, {
    bool isLiveEvent = false,
  }) {
    return SocketCallEvent(
      campaignId: json['campaignId']?.toString(),
      attemptId: json['attemptId']?.toString() ?? '',
      dtmfDigit: json['dtmfDigit']?.toString(),
      eventType: json['eventType']?.toString() ?? 'unknown',
      isLiveEvent: isLiveEvent,
    );
  }
}

/// Socket.IO client service for Live Call Monitoring (`join_campaign`, `call_status_update`, `live_call_event`).
class SocketService {
  io.Socket? _socket;
  final _eventsController = StreamController<SocketCallEvent>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  bool _isConnected = false;

  Stream<SocketCallEvent> get events => _eventsController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _isConnected;

  void connect({String? url}) {
    if (_socket != null) {
      if (!(_socket!.connected)) {
        _socket!.connect();
      }
      return;
    }

    final targetUrl = url ?? ApiConstants.socketUrl;
    _socket = io.io(
      targetUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .enableReconnection()
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      if (!_connectionController.isClosed) {
        _connectionController.add(true);
      }
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      if (!_connectionController.isClosed) {
        _connectionController.add(false);
      }
    });

    _socket!.onConnectError((_) {
      _isConnected = false;
      if (!_connectionController.isClosed) {
        _connectionController.add(false);
      }
    });

    _socket!.on(ApiConstants.socketCallStatusUpdate, (data) {
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        if (!_eventsController.isClosed) {
          _eventsController.add(SocketCallEvent.fromJson(map));
        }
      }
    });

    _socket!.on(ApiConstants.socketLiveCallEvent, (data) {
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        if (!_eventsController.isClosed) {
          _eventsController.add(
            SocketCallEvent.fromJson(map, isLiveEvent: true),
          );
        }
      }
    });

    _socket!.connect();
  }

  void joinCampaign(dynamic campaignId) {
    _socket?.emit(ApiConstants.socketJoinCampaign, campaignId);
  }

  void emitMockEvent(SocketCallEvent event) {
    if (!_eventsController.isClosed) {
      _eventsController.add(event);
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _eventsController.close();
    _connectionController.close();
  }
}
