import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class AuditLogsState extends Equatable {
  const AuditLogsState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<AuditLogModel> items;
  final bool isLoading;
  final String? errorMessage;

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class AuditLogsCubit extends Cubit<AuditLogsState> {
  AuditLogsCubit(this._api)
    : super(const AuditLogsState(items: [], isLoading: false));

  final ApiService _api;

  Future<void> loadLogs({int page = 1, int limit = 50}) async {
    emit(AuditLogsState(items: state.items, isLoading: true));
    try {
      final data = await _api.get(
        ApiConstants.auditLogs,
        queryParameters: {'page': page, 'limit': limit},
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(AuditLogsState(items: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(
        AuditLogsState(
          items: state.items,
          isLoading: false,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        AuditLogsState(
          items: state.items,
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
