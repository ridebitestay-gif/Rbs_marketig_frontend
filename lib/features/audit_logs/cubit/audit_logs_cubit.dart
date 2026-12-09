import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class AuditLogsState extends Equatable {
  const AuditLogsState({required this.items, required this.isLoading});

  final List<AuditLogModel> items;
  final bool isLoading;

  @override
  List<Object?> get props => [items, isLoading];
}

class AuditLogsCubit extends Cubit<AuditLogsState> {
  AuditLogsCubit(this._api)
    : super(
        const AuditLogsState(items: DemoSeedData.auditLogs, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadLogs({int page = 1, int limit = 20}) async {
    emit(AuditLogsState(items: state.items, isLoading: true));
    try {
      final data = await _api.get(
        ApiConstants.auditLogs,
        queryParameters: {'page': page, 'limit': limit},
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : <dynamic>[];
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(AuditLogsState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(AuditLogsState(items: state.items, isLoading: false));
  }

  void logLocal({
    required String actorName,
    required String actorRole,
    required String module,
    required String action,
    required String details,
  }) {
    final now = DateTime.now();
    final ts =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    emit(
      AuditLogsState(
        isLoading: false,
        items: [
          AuditLogModel(
            id: 'aud_${now.millisecondsSinceEpoch}',
            actorName: actorName,
            actorRole: actorRole,
            module: module,
            action: action,
            details: details,
            ipAddress: '127.0.0.1',
            timestamp: ts,
          ),
          ...state.items,
        ],
      ),
    );
  }
}
