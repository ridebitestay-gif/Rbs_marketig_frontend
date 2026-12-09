import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class DashboardState extends Equatable {
  const DashboardState({required this.health, required this.isLoading});

  final HealthStatusModel health;
  final bool isLoading;

  DashboardState copyWith({HealthStatusModel? health, bool? isLoading}) {
    return DashboardState(
      health: health ?? this.health,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [health, isLoading];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._api)
    : super(
        const DashboardState(
          isLoading: false,
          health: HealthStatusModel(
            service: 'rbs-marketing-backend',
            environment: 'local-sandbox',
            providerMode: ApiConstants.providerMode,
            database: 'offline (mock fallback)',
            uptimeSeconds: 0,
            isBackendReachable: false,
          ),
        ),
      );

  final ApiService _api;

  Future<void> checkHealth() async {
    emit(state.copyWith(isLoading: true));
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
    } catch (_) {}
    emit(
      state.copyWith(
        isLoading: false,
        health: const HealthStatusModel(
          service: 'rbs-marketing-backend',
          environment: 'local-sandbox',
          providerMode: ApiConstants.providerMode,
          database: 'offline (mock fallback)',
          uptimeSeconds: 0,
          isBackendReachable: false,
        ),
      ),
    );
  }
}
