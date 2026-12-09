import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../contacts/cubit/contacts_cubit.dart';

class ConsentDndState extends Equatable {
  const ConsentDndState({required this.suppressions, required this.isLoading});

  final List<SuppressionEntryModel> suppressions;
  final bool isLoading;

  ConsentDndState copyWith({
    List<SuppressionEntryModel>? suppressions,
    bool? isLoading,
  }) {
    return ConsentDndState(
      suppressions: suppressions ?? this.suppressions,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [suppressions, isLoading];
}

class ConsentDndCubit extends Cubit<ConsentDndState> {
  ConsentDndCubit(this._api, this._contactsCubit)
    : super(
        const ConsentDndState(
          suppressions: DemoSeedData.suppressionEntries,
          isLoading: false,
        ),
      );

  final ApiService _api;
  final ContactsCubit _contactsCubit;

  Future<void> loadSuppressions() async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _api.get(ApiConstants.suppression);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      if (raw.isNotEmpty) {
        final parsed = raw
            .map(
              (e) => SuppressionEntryModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
        emit(ConsentDndState(suppressions: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> addSuppression(SuppressionEntryModel entry) async {
    try {
      final data = await _api.post(
        ApiConstants.suppression,
        data: entry.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = SuppressionEntryModel.fromJson(data);
        emit(state.copyWith(suppressions: [created, ...state.suppressions]));
        _contactsCubit.suppressByMobile(entry.mobileNumber);
        return;
      }
    } catch (_) {}
    emit(state.copyWith(suppressions: [entry, ...state.suppressions]));
    _contactsCubit.suppressByMobile(entry.mobileNumber);
  }

  Future<void> recordConsent({
    required String contactId,
    required ConsentChannel channel,
    required ConsentStatus status,
    required String source,
    String? proofReference,
  }) async {
    try {
      await _api.post(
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
    } catch (_) {}
  }

  void removeEntry(String id) {
    emit(
      state.copyWith(
        suppressions: state.suppressions.where((e) => e.id != id).toList(),
      ),
    );
  }
}
