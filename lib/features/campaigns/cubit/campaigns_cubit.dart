import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class CampaignsState extends Equatable {
  const CampaignsState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<CampaignModel> items;
  final bool isLoading;
  final String? errorMessage;

  CampaignsState copyWith({
    List<CampaignModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CampaignsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class CampaignsCubit extends Cubit<CampaignsState> {
  CampaignsCubit(this._api)
    : super(const CampaignsState(items: [], isLoading: false));

  final ApiService _api;

  Future<void> loadCampaigns({int page = 1, int limit = 50}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.campaigns,
        queryParameters: {'page': page, 'limit': limit},
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => CampaignModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(CampaignsState(items: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<(CampaignModel?, String?)> createCampaign(
    CampaignModel campaign, {
    required List<int> contactIds,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.campaigns,
        data: campaign.toCreateJson(contactIds: contactIds),
      );
      if (data is Map<String, dynamic>) {
        final created = CampaignModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
        return (created, null);
      }
      await loadCampaigns();
      return (null, null);
    } on ApiException catch (e) {
      return (null, e.message);
    } catch (e) {
      return (null, e.toString());
    }
  }

  Future<(bool, String)> validateCampaign(String id) async {
    try {
      final data = await _api.post(ApiConstants.campaignValidate(id));
      if (data is Map<String, dynamic>) {
        final valid = data['valid'] == true;
        final eligible = data['eligibleCount'] ?? 0;
        final skipped = data['skippedCount'] ?? 0;
        final errors = (data['errors'] as List<dynamic>?) ?? const [];
        if (valid) {
          await loadCampaigns();
          return (true, 'Validated! Eligible=$eligible, Skipped=$skipped');
        }
        return (
          false,
          errors.isNotEmpty
              ? errors.join(', ')
              : 'Validation failed (Eligible=$eligible, Skipped=$skipped)',
        );
      }
      return (false, 'Unexpected validation response');
    } on ApiException catch (e) {
      return (false, e.message);
    } catch (e) {
      return (false, e.toString());
    }
  }

  Future<String?> startCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignStart(id));
      await loadCampaigns();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> pauseCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignPause(id));
      await loadCampaigns();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resumeCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignResume(id));
      await loadCampaigns();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<Map<String, dynamic>?> fetchAnalytics(String id) async {
    try {
      final data = await _api.get(ApiConstants.campaignAnalytics(id));
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
  }
}
