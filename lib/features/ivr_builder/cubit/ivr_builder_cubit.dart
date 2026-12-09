import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class IvrBuilderState extends Equatable {
  const IvrBuilderState({required this.flows, required this.isLoading});

  final List<IvrFlowModel> flows;
  final bool isLoading;

  IvrBuilderState copyWith({List<IvrFlowModel>? flows, bool? isLoading}) {
    return IvrBuilderState(
      flows: flows ?? this.flows,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [flows, isLoading];
}

class IvrBuilderCubit extends Cubit<IvrBuilderState> {
  IvrBuilderCubit(this._api)
    : super(
        const IvrBuilderState(flows: DemoSeedData.ivrFlows, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadFlows() async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(ApiConstants.ivrFlows);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => IvrFlowModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(IvrBuilderState(flows: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<IvrFlowModel> createFlow(IvrFlowModel flow) async {
    try {
      final data = await _api.post(
        ApiConstants.ivrFlows,
        data: flow.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = IvrFlowModel.fromJson(data).copyWith(
          categoryName: flow.categoryName,
          promptScript: flow.promptScript,
        );
        emit(state.copyWith(flows: [created, ...state.flows]));
        return created;
      }
    } catch (_) {}
    emit(state.copyWith(flows: [flow, ...state.flows]));
    return flow;
  }

  void addOption(String flowId, IvrOptionModel option) {
    emit(
      state.copyWith(
        flows: [
          for (final f in state.flows)
            if (f.id == flowId)
              f.copyWith(options: [...f.options, option])
            else
              f,
        ],
      ),
    );
  }

  void updateOption(String flowId, IvrOptionModel option) {
    emit(
      state.copyWith(
        flows: [
          for (final f in state.flows)
            if (f.id == flowId)
              f.copyWith(
                options: [
                  for (final o in f.options)
                    if (o.id == option.id) option else o,
                ],
              )
            else
              f,
        ],
      ),
    );
  }

  void deleteOption(String flowId, String optionId) {
    emit(
      state.copyWith(
        flows: [
          for (final f in state.flows)
            if (f.id == flowId)
              f.copyWith(
                options: f.options.where((o) => o.id != optionId).toList(),
              )
            else
              f,
        ],
      ),
    );
  }
}
