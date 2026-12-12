import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../contacts/cubit/contacts_cubit.dart';

class ConsentDndState extends Equatable {
  const ConsentDndState({
    required this.suppressions,
    required this.consents,
    required this.isLoading,
    this.errorMessage,
  });

  final List<SuppressionEntryModel> suppressions;
  final List<ConsentRecordModel> consents;
  final bool isLoading;
  final String? errorMessage;

  ConsentDndState copyWith({
    List<SuppressionEntryModel>? suppressions,
    List<ConsentRecordModel>? consents,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ConsentDndState(
      suppressions: suppressions ?? this.suppressions,
      consents: consents ?? this.consents,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [suppressions, consents, isLoading, errorMessage];
}

class ConsentDndCubit extends Cubit<ConsentDndState> {
  ConsentDndCubit(this._api, this._contactsCubit)
    : super(
        const ConsentDndState(suppressions: [], consents: [], isLoading: false),
      );

  final ApiService _api;
  final ContactsCubit _contactsCubit;

  Future<void> loadAll({String? contactId}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final supData = await _api.get(ApiConstants.suppression);
      final conData = await _api.get(
        ApiConstants.consents,
        queryParameters: {'contact_id': ?contactId},
      );
      final supList = _extractList(supData)
          .map((e) => SuppressionEntryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final conList = _extractList(conData)
          .map((e) => ConsentRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(
        ConsentDndState(
          suppressions: supList,
          consents: conList,
          isLoading: false,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> addSuppression({
    required String mobileNumber,
    required SuppressionChannel channel,
    required SuppressionReason reason,
    String source = 'admin_manual',
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.suppression,
        data: {
          'mobile_number': mobileNumber,
          'channel': channel.apiValue,
          'reason': reason.apiValue,
          'source': source,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = SuppressionEntryModel.fromJson(data);
        emit(state.copyWith(suppressions: [created, ...state.suppressions]));
      } else {
        await loadAll();
      }
      _contactsCubit.suppressByMobile(mobileNumber);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> recordConsent({
    required String contactId,
    required ConsentChannel channel,
    required ConsentStatus status,
    required String source,
    String? proofReference,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.consents,
        data: {
          'contact_id': int.tryParse(contactId) ?? contactId,
          'channel': channel.apiValue,
          'status': status.apiValue,
          'source': source,
          if (proofReference != null && proofReference.isNotEmpty)
            'proof_reference': proofReference,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = ConsentRecordModel.fromJson(data);
        emit(state.copyWith(consents: [created, ...state.consents]));
      }
      await _contactsCubit.loadContacts();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<(int approved, String? error)> approveContactsBulk(
    List<String> contactIds, {
    String source = 'admin_bulk_verification',
  }) async {
    var count = 0;
    String? lastError;
    for (final id in contactIds) {
      try {
        await _api.post(
          ApiConstants.consents,
          data: {
            'contact_id': int.tryParse(id) ?? id,
            'channel': ConsentChannel.voice.apiValue,
            'status': ConsentStatus.approved.apiValue,
            'source': source,
          },
        );
        count++;
      } on ApiException catch (e) {
        lastError = e.message;
      } catch (e) {
        lastError = e.toString();
      }
    }
    await _contactsCubit.loadContacts();
    return (count, lastError);
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is Map<String, dynamic>) {
      return (data['items'] as List<dynamic>?) ?? const [];
    }
    if (data is List<dynamic>) return data;
    return const [];
  }
}
