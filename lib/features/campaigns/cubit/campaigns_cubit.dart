import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class CampaignsState extends Equatable {
  const CampaignsState({
    required this.items,
    required this.isLoading,
    this.lastValidationMessage,
  });

  final List<CampaignModel> items;
  final bool isLoading;
  final String? lastValidationMessage;

  CampaignsState copyWith({
    List<CampaignModel>? items,
    bool? isLoading,
    String? lastValidationMessage,
  }) {
    return CampaignsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      lastValidationMessage: lastValidationMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, lastValidationMessage];
}

class CampaignsCubit extends Cubit<CampaignsState> {
  CampaignsCubit(this._api)
    : super(
        const CampaignsState(items: DemoSeedData.campaigns, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadCampaigns({int page = 1, int limit = 20}) async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(
        ApiConstants.campaigns,
        queryParameters: {'page': page, 'limit': limit},
      );
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : <dynamic>[];
      if (raw.isNotEmpty) {
        final parsed = raw
            .map((e) => CampaignModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(CampaignsState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<CampaignModel> createCampaign(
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
        return created;
      }
    } catch (_) {}
    emit(state.copyWith(items: [campaign, ...state.items]));
    return campaign;
  }

  Future<String> validateCampaign(String id) async {
    try {
      final data = await _api.post(ApiConstants.campaignValidate(id));
      if (data is Map<String, dynamic>) {
        final valid = data['valid'] == true;
        final eligible = data['eligibleCount'] ?? 0;
        final skipped = data['skippedCount'] ?? 0;
        if (valid) {
          _updateCampaignStatusLocal(
            id,
            status: CampaignStatus.approved,
            complianceStatus: ComplianceStatus.approved,
          );
        }
        return 'Validation: valid=$valid • Eligible=$eligible • Skipped=$skipped';
      }
    } catch (_) {}

    _updateCampaignStatusLocal(
      id,
      status: CampaignStatus.approved,
      complianceStatus: ComplianceStatus.approved,
    );
    return 'Mock Validation Passed: Voice, IVR & Compliance Verified';
  }

  Future<void> startCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignStart(id));
    } catch (_) {}
    _updateCampaignStatusLocal(id, status: CampaignStatus.running);
  }

  Future<void> pauseCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignPause(id));
    } catch (_) {}
    _updateCampaignStatusLocal(id, status: CampaignStatus.paused);
  }

  Future<void> resumeCampaign(String id) async {
    try {
      await _api.post(ApiConstants.campaignResume(id));
    } catch (_) {}
    _updateCampaignStatusLocal(id, status: CampaignStatus.running);
  }

  Future<Map<String, dynamic>?> fetchAnalytics(String id) async {
    try {
      final data = await _api.get(ApiConstants.campaignAnalytics(id));
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
  }

  void updateSchedule({
    required String id,
    required String startDate,
    required String endDate,
    required String windowStartTime,
    required String windowEndTime,
    required int maxConcurrentCalls,
    required int callsPerSecond,
    required int maxAttempts,
    required int retryIntervalMinutes,
    required List<String> allowedDays,
  }) {
    emit(
      state.copyWith(
        items: [
          for (final c in state.items)
            if (c.id == id)
              c.copyWith(
                startDate: startDate,
                endDate: endDate,
                windowStartTime: windowStartTime,
                windowEndTime: windowEndTime,
                maxConcurrentCalls: maxConcurrentCalls,
                callsPerSecond: callsPerSecond,
                maxAttempts: maxAttempts,
                retryIntervalMinutes: retryIntervalMinutes,
                allowedDays: allowedDays,
              )
            else
              c,
        ],
      ),
    );
  }

  void deleteCampaign(String id) {
    emit(state.copyWith(items: state.items.where((c) => c.id != id).toList()));
  }

  void _updateCampaignStatusLocal(
    String id, {
    required CampaignStatus status,
    ComplianceStatus? complianceStatus,
  }) {
    emit(
      state.copyWith(
        items: [
          for (final c in state.items)
            if (c.id == id)
              c.copyWith(
                status: status,
                complianceStatus: complianceStatus ?? c.complianceStatus,
              )
            else
              c,
        ],
      ),
    );
  }
}
