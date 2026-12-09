import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class WhatsappState extends Equatable {
  const WhatsappState({
    required this.templates,
    required this.logs,
    required this.isLoading,
  });

  final List<WhatsappTemplateModel> templates;
  final List<WhatsappLogModel> logs;
  final bool isLoading;

  WhatsappState copyWith({
    List<WhatsappTemplateModel>? templates,
    List<WhatsappLogModel>? logs,
    bool? isLoading,
  }) {
    return WhatsappState(
      templates: templates ?? this.templates,
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [templates, logs, isLoading];
}

class WhatsappCubit extends Cubit<WhatsappState> {
  WhatsappCubit(this._api)
    : super(
        const WhatsappState(
          templates: DemoSeedData.whatsappTemplates,
          logs: DemoSeedData.whatsappLogs,
          isLoading: false,
        ),
      );

  final ApiService _api;

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true));
    try {
      final tData = await _api.get(ApiConstants.whatsappTemplates);
      final lData = await _api.get(ApiConstants.whatsappLogs);
      final tList = _extractList(tData)
          .map((e) => WhatsappTemplateModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final lList = _extractList(lData)
          .map((e) => WhatsappLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (tList.isNotEmpty || lList.isNotEmpty) {
        emit(
          WhatsappState(
            templates: tList.isNotEmpty ? tList : state.templates,
            logs: lList.isNotEmpty ? lList : state.logs,
            isLoading: false,
          ),
        );
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> createTemplate(WhatsappTemplateModel template) async {
    try {
      final data = await _api.post(
        ApiConstants.whatsappTemplates,
        data: template.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = WhatsappTemplateModel.fromJson(data);
        emit(state.copyWith(templates: [created, ...state.templates]));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(templates: [template, ...state.templates]));
  }

  void updateTemplate(WhatsappTemplateModel updated) {
    emit(
      state.copyWith(
        templates: [
          for (final t in state.templates)
            if (t.id == updated.id) updated else t,
        ],
      ),
    );
  }

  void deleteTemplate(String id) {
    emit(
      state.copyWith(
        templates: state.templates.where((t) => t.id != id).toList(),
      ),
    );
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is Map<String, dynamic>) {
      return (data['items'] as List<dynamic>?) ?? const [];
    }
    if (data is List<dynamic>) return data;
    return const [];
  }
}
