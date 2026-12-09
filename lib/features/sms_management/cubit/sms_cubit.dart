import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class SmsState extends Equatable {
  const SmsState({
    required this.templates,
    required this.logs,
    required this.isLoading,
  });

  final List<SmsTemplateModel> templates;
  final List<SmsLogModel> logs;
  final bool isLoading;

  SmsState copyWith({
    List<SmsTemplateModel>? templates,
    List<SmsLogModel>? logs,
    bool? isLoading,
  }) {
    return SmsState(
      templates: templates ?? this.templates,
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [templates, logs, isLoading];
}

class SmsCubit extends Cubit<SmsState> {
  SmsCubit(this._api)
    : super(
        const SmsState(
          templates: DemoSeedData.smsTemplates,
          logs: DemoSeedData.smsLogs,
          isLoading: false,
        ),
      );

  final ApiService _api;

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true));
    try {
      final tData = await _api.get(ApiConstants.smsTemplates);
      final lData = await _api.get(ApiConstants.smsLogs);
      final tList = _extractList(tData)
          .map((e) => SmsTemplateModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final lList = _extractList(
        lData,
      ).map((e) => SmsLogModel.fromJson(e as Map<String, dynamic>)).toList();
      if (tList.isNotEmpty || lList.isNotEmpty) {
        emit(
          SmsState(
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

  Future<void> createTemplate(SmsTemplateModel template) async {
    try {
      final data = await _api.post(
        ApiConstants.smsTemplates,
        data: template.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = SmsTemplateModel.fromJson(data);
        emit(state.copyWith(templates: [created, ...state.templates]));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(templates: [template, ...state.templates]));
  }

  void updateTemplate(SmsTemplateModel updated) {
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

  void retryLog(String id) {
    emit(
      state.copyWith(
        logs: [
          for (final l in state.logs)
            if (l.id == id) l.copyWith(status: SmsLogStatus.queued) else l,
        ],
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
