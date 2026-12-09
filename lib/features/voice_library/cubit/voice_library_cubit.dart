import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class VoiceLibraryState extends Equatable {
  const VoiceLibraryState({required this.items, required this.isLoading});

  final List<VoiceAssetModel> items;
  final bool isLoading;

  VoiceLibraryState copyWith({List<VoiceAssetModel>? items, bool? isLoading}) {
    return VoiceLibraryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [items, isLoading];
}

class VoiceLibraryCubit extends Cubit<VoiceLibraryState> {
  VoiceLibraryCubit(this._api)
    : super(
        const VoiceLibraryState(
          items: DemoSeedData.voiceAssets,
          isLoading: false,
        ),
      );

  final ApiService _api;

  Future<void> loadVoiceAssets() async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(ApiConstants.voiceAssets);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => VoiceAssetModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(VoiceLibraryState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> uploadVoiceAsset({
    Uint8List? bytes,
    required String fileName,
    required String title,
    required String language,
    required String categoryName,
    required int durationSeconds,
    required String version,
    required String uploadedBy,
    required String transcript,
  }) async {
    try {
      if (bytes != null) {
        final data = await _api.uploadMultipart(
          ApiConstants.voiceAssets,
          fileField: 'audio',
          bytes: bytes,
          filename: fileName,
          fields: {
            'title': title,
            'language': language,
            'duration_seconds': durationSeconds,
          },
        );
        if (data is Map<String, dynamic>) {
          final created = VoiceAssetModel.fromJson(data).copyWith(
            categoryName: categoryName,
            version: version,
            uploadedBy: uploadedBy,
            transcript: transcript,
          );
          emit(state.copyWith(items: [created, ...state.items]));
          return;
        }
      }
    } catch (_) {}

    emit(
      state.copyWith(
        items: [
          VoiceAssetModel(
            id: 'voc_${DateTime.now().millisecondsSinceEpoch}',
            title: title,
            fileName: fileName,
            fileUrl: '${ApiConstants.mediaBaseUrl}/voice/$fileName',
            language: language,
            categoryName: categoryName,
            durationSeconds: durationSeconds,
            version: version,
            uploadedBy: uploadedBy,
            uploadedAt: '2026-12-08',
            transcript: transcript,
            isApproved: true,
          ),
          ...state.items,
        ],
      ),
    );
  }

  void toggleApproval(String id) {
    emit(
      state.copyWith(
        items: [
          for (final v in state.items)
            if (v.id == id) v.copyWith(isApproved: !v.isApproved) else v,
        ],
      ),
    );
  }

  void deleteVoiceAsset(String id) {
    emit(state.copyWith(items: state.items.where((v) => v.id != id).toList()));
  }
}
