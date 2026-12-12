import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class IvrBuilderState extends Equatable {
  const IvrBuilderState({
    required this.flows,
    required this.isLoading,
    this.errorMessage,
  });

  final List<IvrFlowModel> flows;
  final bool isLoading;
  final String? errorMessage;

  IvrBuilderState copyWith({
    List<IvrFlowModel>? flows,
    bool? isLoading,
    String? errorMessage,
  }) {
    return IvrBuilderState(
      flows: flows ?? this.flows,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [flows, isLoading, errorMessage];
}

class IvrBuilderCubit extends Cubit<IvrBuilderState> {
  IvrBuilderCubit(this._api)
    : super(const IvrBuilderState(flows: [], isLoading: false));

  final ApiService _api;

  Future<void> loadFlows() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(ApiConstants.ivrFlows);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => IvrFlowModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(IvrBuilderState(flows: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<(IvrFlowModel?, String?)> createFlow(IvrFlowModel flow) async {
    try {
      final data = await _api.post(
        ApiConstants.ivrFlows,
        data: flow.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = IvrFlowModel.fromJson(data);
        emit(state.copyWith(flows: [created, ...state.flows]));
        return (created, null);
      }
      await loadFlows();
      return (null, null);
    } on ApiException catch (e) {
      return (null, e.message);
    } catch (e) {
      return (null, e.toString());
    }
  }
}
