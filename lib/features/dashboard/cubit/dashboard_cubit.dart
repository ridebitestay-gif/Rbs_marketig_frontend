import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class DashboardState extends Equatable {
  const DashboardState({
    required this.health,
    required this.isLoading,
    this.errorMessage,
  });

  final HealthStatusModel health;
  final bool isLoading;
  final String? errorMessage;

  DashboardState copyWith({
    HealthStatusModel? health,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DashboardState(
      health: health ?? this.health,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [health, isLoading, errorMessage];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._api)
    : super(
        const DashboardState(
          isLoading: false,
          health: HealthStatusModel(
            service: 'rbs-marketing-backend',
            environment: 'checking',
            providerMode: ApiConstants.providerMode,
            database: 'checking...',
            uptimeSeconds: 0,
            isBackendReachable: false,
          ),
        ),
      );

  final ApiService _api;

  Future<void> checkHealth() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(ApiConstants.health);
      if (data is Map<String, dynamic>) {
        emit(
          DashboardState(
            isLoading: false,
            health: HealthStatusModel.fromJson(data),
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unexpected health payload',
        ),
      );
    } on ApiException catch (e) {
      emit(
        DashboardState(
          isLoading: false,
          errorMessage: e.message,
          health: const HealthStatusModel(
            service: 'rbs-marketing-backend',
            environment: 'unreachable',
            providerMode: ApiConstants.providerMode,
            database: 'disconnected',
            uptimeSeconds: 0,
            isBackendReachable: false,
          ),
        ),
      );
    } catch (e) {
      emit(
        DashboardState(
          isLoading: false,
          errorMessage: e.toString(),
          health: const HealthStatusModel(
            service: 'rbs-marketing-backend',
            environment: 'unreachable',
            providerMode: ApiConstants.providerMode,
            database: 'disconnected',
            uptimeSeconds: 0,
            isBackendReachable: false,
          ),
        ),
      );
    }
  }
}
