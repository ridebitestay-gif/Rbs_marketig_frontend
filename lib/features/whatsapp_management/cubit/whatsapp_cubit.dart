import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class WhatsappState extends Equatable {
  const WhatsappState({
    required this.templates,
    required this.logs,
    required this.isLoading,
    this.errorMessage,
  });

  final List<WhatsappTemplateModel> templates;
  final List<WhatsappLogModel> logs;
  final bool isLoading;
  final String? errorMessage;

  WhatsappState copyWith({
    List<WhatsappTemplateModel>? templates,
    List<WhatsappLogModel>? logs,
    bool? isLoading,
    String? errorMessage,
  }) {
    return WhatsappState(
      templates: templates ?? this.templates,
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [templates, logs, isLoading, errorMessage];
}

class WhatsappCubit extends Cubit<WhatsappState> {
  WhatsappCubit(this._api)
    : super(const WhatsappState(templates: [], logs: [], isLoading: false));

  final ApiService _api;

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final tData = await _api.get(ApiConstants.whatsappTemplates);
      final lData = await _api.get(ApiConstants.whatsappLogs);
      final tList = _extractList(tData)
          .map((e) => WhatsappTemplateModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final lList = _extractList(lData)
          .map((e) => WhatsappLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(WhatsappState(templates: tList, logs: lList, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> createTemplate({
    required String name,
    String? bspTemplateId,
    required String language,
    required String category,
    required String bodyText,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.whatsappTemplates,
        data: {
          'name': name,
          if (bspTemplateId != null && bspTemplateId.isNotEmpty)
            'bsp_template_id': bspTemplateId,
          'language': language,
          'category': category,
          'body_text': bodyText,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = WhatsappTemplateModel.fromJson(data);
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
