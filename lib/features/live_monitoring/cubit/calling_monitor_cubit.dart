import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../../utils/socket_service.dart';

class CallingMonitorState extends Equatable {
  const CallingMonitorState({
    required this.calls,
    required this.responses,
    required this.liveEvents,
    required this.socketConnected,
    required this.joinedCampaignId,
    required this.isLoading,
    this.errorMessage,
  });

  final List<CallRecordModel> calls;
  final List<CallRecordModel> responses;
  final List<SocketCallEvent> liveEvents;
  final bool socketConnected;
  final String? joinedCampaignId;
  final bool isLoading;
  final String? errorMessage;

  CallingMonitorState copyWith({
    List<CallRecordModel>? calls,
    List<CallRecordModel>? responses,
    List<SocketCallEvent>? liveEvents,
    bool? socketConnected,
    String? joinedCampaignId,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CallingMonitorState(
      calls: calls ?? this.calls,
      responses: responses ?? this.responses,
      liveEvents: liveEvents ?? this.liveEvents,
      socketConnected: socketConnected ?? this.socketConnected,
      joinedCampaignId: joinedCampaignId ?? this.joinedCampaignId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    calls,
    responses,
    liveEvents,
    socketConnected,
    joinedCampaignId,
    isLoading,
    errorMessage,
  ];
}

class CallingMonitorCubit extends Cubit<CallingMonitorState> {
  CallingMonitorCubit(this._api, this._socket)
    : super(
        const CallingMonitorState(
          calls: [],
          responses: [],
          liveEvents: [],
          socketConnected: false,
          joinedCampaignId: null,
          isLoading: false,
        ),
      ) {
    _connSub = _socket.connectionStream.listen((connected) {
      emit(state.copyWith(socketConnected: connected));
      if (connected && state.joinedCampaignId != null) {
        _socket.joinCampaign(
          int.tryParse(state.joinedCampaignId!) ?? state.joinedCampaignId,
        );
      }
    });
    _eventSub = _socket.events.listen(_handleSocketEvent);
  }

  final ApiService _api;
  final SocketService _socket;
  StreamSubscription<bool>? _connSub;
  StreamSubscription<SocketCallEvent>? _eventSub;

  void connectSocketAndJoin({String? campaignId}) {
    _socket.connect();
    if (campaignId != null && campaignId.isNotEmpty) {
      _socket.joinCampaign(int.tryParse(campaignId) ?? campaignId);
      emit(state.copyWith(joinedCampaignId: campaignId));
    }
  }

  Future<void> loadCalls({String? campaignId, int page = 1}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.callingCalls,
        queryParameters: {
          'page': page,
          'limit': 50,
          'campaign_id': ?campaignId,
        },
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => CallRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(state.copyWith(calls: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> loadResponses({String? campaignId, String? leadStatus}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.callingResponses,
        queryParameters: {
          'page': 1,
          'limit': 50,
          'campaign_id': ?campaignId,
          'lead_status': ?leadStatus,
        },
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => CallRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(state.copyWith(responses: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _handleSocketEvent(SocketCallEvent event) {
    final nextEvents = [event, ...state.liveEvents].take(30).toList();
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

  @override
  Future<void> close() {
    _connSub?.cancel();
    _eventSub?.cancel();
    return super.close();
  }
}
