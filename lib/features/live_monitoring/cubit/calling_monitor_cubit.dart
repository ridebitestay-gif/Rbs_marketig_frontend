import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../../utils/socket_service.dart';

class CallingMonitorState extends Equatable {
  const CallingMonitorState({
    required this.calls,
    required this.liveEvents,
    required this.socketConnected,
    required this.joinedCampaignId,
    required this.isLoading,
  });

  final List<CallRecordModel> calls;
  final List<SocketCallEvent> liveEvents;
  final bool socketConnected;
  final String? joinedCampaignId;
  final bool isLoading;

  CallingMonitorState copyWith({
    List<CallRecordModel>? calls,
    List<SocketCallEvent>? liveEvents,
    bool? socketConnected,
    String? joinedCampaignId,
    bool? isLoading,
  }) {
    return CallingMonitorState(
      calls: calls ?? this.calls,
      liveEvents: liveEvents ?? this.liveEvents,
      socketConnected: socketConnected ?? this.socketConnected,
      joinedCampaignId: joinedCampaignId ?? this.joinedCampaignId,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
    calls,
    liveEvents,
    socketConnected,
    joinedCampaignId,
    isLoading,
  ];
}

class CallingMonitorCubit extends Cubit<CallingMonitorState> {
  CallingMonitorCubit(this._api, this._socket)
    : super(
        const CallingMonitorState(
          calls: DemoSeedData.calls,
          liveEvents: [],
          socketConnected: false,
          joinedCampaignId: null,
          isLoading: false,
        ),
      ) {
    _connSub = _socket.connectionStream.listen((connected) {
      emit(state.copyWith(socketConnected: connected));
      if (connected && state.joinedCampaignId != null) {
        _socket.joinCampaign(state.joinedCampaignId);
      }
    });
    _eventSub = _socket.events.listen(_handleSocketEvent);
  }

  final ApiService _api;
  final SocketService _socket;
  StreamSubscription<bool>? _connSub;
  StreamSubscription<SocketCallEvent>? _eventSub;

  void connectSocketAndJoin({String campaignId = '1'}) {
    _socket.connect();
    _socket.joinCampaign(int.tryParse(campaignId) ?? campaignId);
    emit(state.copyWith(joinedCampaignId: campaignId));
  }

  Future<void> loadCalls({String? campaignId, int page = 1}) async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(
        ApiConstants.callingCalls,
        queryParameters: {
          'page': page,
          'limit': 20,
          'campaign_id': ?campaignId,
        },
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : <dynamic>[];
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => CallRecordModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(state.copyWith(calls: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> loadResponses({String? campaignId, String? leadStatus}) async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(
        ApiConstants.callingResponses,
        queryParameters: {
          'page': 1,
          'limit': 20,
          'campaign_id': ?campaignId,
          'lead_status': ?leadStatus,
        },
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : <dynamic>[];
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => CallRecordModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(state.copyWith(calls: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  void _handleSocketEvent(SocketCallEvent event) {
    final nextEvents = [event, ...state.liveEvents].take(20).toList();
    final updatedCalls = [
      for (final call in state.calls)
        if (call.id == event.attemptId)
          call.copyWith(
            status: CallAttemptStatus.fromApi(event.eventType),
            dtmfInput: event.dtmfDigit ?? call.dtmfInput,
            leadStatus: switch (event.dtmfDigit) {
              '1' => LeadStatus.interested,
              '2' => LeadStatus.notInterested,
              '3' => LeadStatus.callback,
              '9' => LeadStatus.optOut,
              _ => call.leadStatus,
            },
            notes:
                'Socket.IO: ${event.eventType}'
                '${event.dtmfDigit != null ? " (DTMF ${event.dtmfDigit})" : ""}',
          )
        else
          call,
    ];
    emit(state.copyWith(calls: updatedCalls, liveEvents: nextEvents));
  }

  void simulateLiveTick() {
    final nextCalls = [
      for (final call in state.calls)
        if (call.status == CallAttemptStatus.queued)
          call.copyWith(
            status: CallAttemptStatus.ringing,
            followUpStatus: 'ringing',
            notes: 'Dialing via Telephony Worker...',
          )
        else if (call.status == CallAttemptStatus.ringing)
          call.copyWith(
            status: CallAttemptStatus.answered,
            durationSeconds: 12,
            notes: 'Customer answered - Marathi IVR playing',
          )
        else if (call.status == CallAttemptStatus.answered)
          call.copyWith(
            status: CallAttemptStatus.completed,
            dtmfInput: '1',
            leadStatus: LeadStatus.interested,
            durationSeconds: 45,
            smsTriggered: true,
            followUpStatus: 'callback',
            notes: 'Pressed 1 (Simulated Socket Event)',
          )
        else
          call,
    ];
    final event = SocketCallEvent(
      campaignId: state.joinedCampaignId ?? '1',
      attemptId: '104',
      dtmfDigit: '1',
      eventType: 'completed',
      isLiveEvent: true,
    );
    emit(
      state.copyWith(
        calls: nextCalls,
        liveEvents: [event, ...state.liveEvents].take(20).toList(),
      ),
    );
  }

  void updateFollowUp({
    required String id,
    required LeadStatus leadStatus,
    required String notes,
  }) {
    emit(
      state.copyWith(
        calls: [
          for (final c in state.calls)
            if (c.id == id)
              c.copyWith(
                leadStatus: leadStatus,
                followUpStatus: leadStatus.apiValue,
                notes: notes,
              )
            else
              c,
        ],
      ),
    );
  }

  @override
  Future<void> close() {
    _connSub?.cancel();
    _eventSub?.cancel();
    return super.close();
  }
}
