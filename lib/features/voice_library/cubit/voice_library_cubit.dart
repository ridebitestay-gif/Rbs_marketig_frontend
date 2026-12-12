import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class VoiceLibraryState extends Equatable {
  const VoiceLibraryState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<VoiceAssetModel> items;
  final bool isLoading;
  final String? errorMessage;

  VoiceLibraryState copyWith({
    List<VoiceAssetModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return VoiceLibraryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class VoiceLibraryCubit extends Cubit<VoiceLibraryState> {
  VoiceLibraryCubit(this._api)
    : super(const VoiceLibraryState(items: [], isLoading: false));

  final ApiService _api;

  Future<void> loadVoiceAssets() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(ApiConstants.voiceAssets);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => VoiceAssetModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(VoiceLibraryState(items: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> uploadVoiceAsset({
    required Uint8List bytes,
    required String fileName,
    required String title,
    required String language,
    int? durationSeconds,
  }) async {
    try {
      final data = await _api.uploadMultipart(
        ApiConstants.voiceAssets,
        fileField: 'audio',
        bytes: bytes,
        filename: fileName,
        fields: {
          'title': title,
          'language': language,
          if (durationSeconds != null)
            'duration_seconds': durationSeconds.toString(),
        },
      );
      if (data is Map<String, dynamic>) {
        final created = VoiceAssetModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
        return null;
      }
      await loadVoiceAssets();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}
