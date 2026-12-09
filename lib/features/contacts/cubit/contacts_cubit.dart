import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class ContactsState extends Equatable {
  const ContactsState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<ContactModel> items;
  final bool isLoading;
  final String? errorMessage;

  ContactsState copyWith({
    List<ContactModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ContactsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this._api)
    : super(
        const ContactsState(items: DemoSeedData.contacts, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadContacts({
    int page = 1,
    int limit = 20,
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
          : <dynamic>[];
      if (rawItems.isNotEmpty) {
        final parsed = rawItems
            .map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(ContactsState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> addContact(ContactModel contact) async {
    try {
      final data = await _api.post(
        ApiConstants.contacts,
        data: contact.toCreateJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = ContactModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(items: [contact, ...state.items]));
  }

  void addImportedContacts(List<ContactModel> contacts) {
    emit(state.copyWith(items: [...contacts, ...state.items]));
  }

  void updateContact(ContactModel updated) {
    emit(
      state.copyWith(
        items: [
          for (final c in state.items)
            if (c.id == updated.id) updated else c,
        ],
      ),
    );
  }

  void deleteContact(String id) {
    emit(state.copyWith(items: state.items.where((c) => c.id != id).toList()));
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
