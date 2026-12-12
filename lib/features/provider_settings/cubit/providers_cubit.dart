import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class ProvidersState extends Equatable {
  const ProvidersState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<ProviderConfigModel> items;
  final bool isLoading;
  final String? errorMessage;

  ProvidersState copyWith({
    List<ProviderConfigModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProvidersState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class ProvidersCubit extends Cubit<ProvidersState> {
  ProvidersCubit(this._api)
    : super(const ProvidersState(items: [], isLoading: false));

  final ApiService _api;

  Future<void> loadProviders() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(ApiConstants.providers);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => ProviderConfigModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(ProvidersState(items: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> saveProvider({
    required ProviderChannel channel,
    required String providerName,
    required String displayName,
    required ProviderMode mode,
    Map<String, dynamic> configJson = const {},
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.providers,
        data: {
          'channel': channel.apiValue,
          'provider_name': providerName,
          'display_name': displayName,
          'mode': mode.apiValue,
          'config_json': configJson,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = ProviderConfigModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
      } else {
        await loadProviders();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}
