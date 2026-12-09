import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class ProvidersState extends Equatable {
  const ProvidersState({required this.items, required this.isLoading});

  final List<ProviderConfigModel> items;
  final bool isLoading;

  ProvidersState copyWith({List<ProviderConfigModel>? items, bool? isLoading}) {
    return ProvidersState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [items, isLoading];
}

class ProvidersCubit extends Cubit<ProvidersState> {
  ProvidersCubit(this._api)
    : super(
        const ProvidersState(items: DemoSeedData.providers, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadProviders() async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(ApiConstants.providers);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => ProviderConfigModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(ProvidersState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> saveProvider(ProviderConfigModel updated) async {
    try {
      await _api.post(ApiConstants.providers, data: updated.toCreateJson());
    } catch (_) {}
    emit(
      state.copyWith(
        items: [
          for (final p in state.items)
            if (p.id == updated.id) updated else p,
        ],
      ),
    );
  }
}
