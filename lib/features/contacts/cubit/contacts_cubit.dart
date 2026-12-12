import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class ContactsState extends Equatable {
  const ContactsState({
    required this.items,
    required this.total,
    required this.isLoading,
    this.errorMessage,
  });

  final List<ContactModel> items;
  final int total;
  final bool isLoading;
  final String? errorMessage;

  ContactsState copyWith({
    List<ContactModel>? items,
    int? total,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ContactsState(
      items: items ?? this.items,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, total, isLoading, errorMessage];
}

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this._api)
    : super(const ContactsState(items: [], total: 0, isLoading: false));

  final ApiService _api;

  Future<void> loadContacts({
    int page = 1,
    int limit = 100,
    String? categoryId,
    String? consentStatus,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.contacts,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (categoryId != null && categoryId.isNotEmpty)
            'category_id': categoryId,
          if (consentStatus != null && consentStatus.isNotEmpty)
            'consent_status': consentStatus,
        },
      );
      final rawItems = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final total = data is Map<String, dynamic>
          ? ((data['total'] as num?)?.toInt() ?? rawItems.length)
          : rawItems.length;
      final parsed = rawItems
          .map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // If fetching unfiltered directory and backend has > 100 contacts, load up to 5 pages
      // so categories created later (e.g. Hotels) are still available in campaign setup.
      if (page == 1 && categoryId == null && total > parsed.length) {
        var nextPage = 2;
        while (parsed.length < total && nextPage <= 5) {
          final more = await _api.get(
            ApiConstants.contacts,
            queryParameters: {
              'page': nextPage,
              'limit': limit,
              if (consentStatus != null && consentStatus.isNotEmpty)
                'consent_status': consentStatus,
            },
          );
          final moreRaw = more is Map<String, dynamic>
              ? (more['items'] as List<dynamic>? ?? [])
              : (more is List ? more : <dynamic>[]);
          if (moreRaw.isEmpty) break;
          parsed.addAll(
            moreRaw.map(
              (e) => ContactModel.fromJson(e as Map<String, dynamic>),
            ),
          );
          nextPage++;
        }
      }

      emit(ContactsState(items: parsed, total: total, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> addContact(ContactModel contact) async {
    try {
      final data = await _api.post(
        ApiConstants.contacts,
        data: contact.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = ContactModel.fromJson(data);
        emit(
          state.copyWith(
            items: [created, ...state.items],
            total: state.total + 1,
          ),
        );
        return null;
      }
      await loadContacts();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  void suppressByMobile(String mobile) {
    emit(
      state.copyWith(
        items: [
          for (final c in state.items)
            if (c.mobileNumber == mobile)
              c.copyWith(
                isSuppressed: true,
                consentStatus: ConsentStatus.revoked,
              )
            else
              c,
        ],
      ),
    );
  }
}
