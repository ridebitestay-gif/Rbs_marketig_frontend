import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class SmsState extends Equatable {
  const SmsState({
    required this.templates,
    required this.logs,
    required this.isLoading,
    this.errorMessage,
  });

  final List<SmsTemplateModel> templates;
  final List<SmsLogModel> logs;
  final bool isLoading;
  final String? errorMessage;

  SmsState copyWith({
    List<SmsTemplateModel>? templates,
    List<SmsLogModel>? logs,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SmsState(
      templates: templates ?? this.templates,
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [templates, logs, isLoading, errorMessage];
}

class SmsCubit extends Cubit<SmsState> {
  SmsCubit(this._api)
    : super(const SmsState(templates: [], logs: [], isLoading: false));

  final ApiService _api;

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final tData = await _api.get(ApiConstants.smsTemplates);
      final lData = await _api.get(ApiConstants.smsLogs);
      final tList = _extractList(tData)
          .map((e) => SmsTemplateModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final lList = _extractList(
        lData,
      ).map((e) => SmsLogModel.fromJson(e as Map<String, dynamic>)).toList();
      emit(SmsState(templates: tList, logs: lList, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> createTemplate({
    required String name,
    String? dltTemplateId,
    String? senderHeader,
    required String content,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.smsTemplates,
        data: {
          'name': name,
          if (dltTemplateId != null && dltTemplateId.isNotEmpty)
            'dlt_template_id': dltTemplateId,
          if (senderHeader != null && senderHeader.isNotEmpty)
            'sender_header': senderHeader,
          'content': content,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = SmsTemplateModel.fromJson(data);
        emit(state.copyWith(templates: [created, ...state.templates]));
      } else {
        await loadAll();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is Map<String, dynamic>) {
      return (data['items'] as List<dynamic>?) ?? const [];
    }
    if (data is List<dynamic>) return data;
    return const [];
  }
}
