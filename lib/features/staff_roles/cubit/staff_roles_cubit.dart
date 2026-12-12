import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class StaffRolesState extends Equatable {
  const StaffRolesState({
    required this.staff,
    required this.roles,
    required this.isLoading,
    this.errorMessage,
  });

  final List<StaffMemberModel> staff;
  final List<RoleModel> roles;
  final bool isLoading;
  final String? errorMessage;

  StaffRolesState copyWith({
    List<StaffMemberModel>? staff,
    List<RoleModel>? roles,
    bool? isLoading,
    String? errorMessage,
  }) {
    return StaffRolesState(
      staff: staff ?? this.staff,
      roles: roles ?? this.roles,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [staff, roles, isLoading, errorMessage];
}

class StaffRolesCubit extends Cubit<StaffRolesState> {
  StaffRolesCubit(this._api)
    : super(const StaffRolesState(staff: [], roles: [], isLoading: false));

  final ApiService _api;

  Future<void> loadRoles() async {
    try {
      final data = await _api.get(ApiConstants.roles);
      final raw = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = raw
          .map((e) => RoleModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(state.copyWith(roles: parsed));
    } catch (_) {}
  }

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final rolesFuture = _api.get(ApiConstants.roles);
      final adminsFuture = _api.get(
        ApiConstants.admins,
        queryParameters: {'page': 1, 'limit': 50},
      );
      final rolesData = await rolesFuture;
      final adminsData = await adminsFuture;

      final rawRoles = rolesData is Map<String, dynamic>
          ? (rolesData['items'] as List<dynamic>? ?? [])
          : (rolesData is List ? rolesData : <dynamic>[]);
      final rawAdmins = adminsData is Map<String, dynamic>
          ? (adminsData['items'] as List<dynamic>? ?? [])
          : (adminsData is List ? adminsData : <dynamic>[]);

      emit(
        StaffRolesState(
          staff: rawAdmins
              .map((e) => StaffMemberModel.fromJson(e as Map<String, dynamic>))
              .toList(),
          roles: rawRoles
              .map((e) => RoleModel.fromJson(e as Map<String, dynamic>))
              .toList(),
          isLoading: false,
        ),
      );
    } on ApiException catch (e) {
      await loadRoles();
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      await loadRoles();
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> addStaff({
    required String fullName,
    required String email,
    required String password,
    String? mobile,
    required AdminUserType usertype,
    int? roleId,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.admins,
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
          if (mobile != null && mobile.isNotEmpty) 'mobile': mobile,
          'usertype': usertype.apiValue,
          'role_id': ?roleId,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = StaffMemberModel.fromJson(data);
        emit(state.copyWith(staff: [created, ...state.staff]));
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

  Future<String?> createRole({
    required String name,
    String? description,
    List<String> permissions = const [],
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.roles,
        data: {
          'name': name,
          if (description != null && description.isNotEmpty)
            'description': description,
          'permissions': permissions,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = RoleModel.fromJson(data);
        emit(state.copyWith(roles: [...state.roles, created]));
      } else {
        await loadRoles();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateRole({
    required String id,
    required String name,
    String? description,
    required List<String> permissions,
  }) async {
    try {
      final data = await _api.put(
        ApiConstants.roleById(id),
        data: {
          'name': name,
          'description': description ?? '',
          'permissions': permissions,
        },
      );
      if (data is Map<String, dynamic>) {
        final updated = RoleModel.fromJson(data);
        emit(
          state.copyWith(
            roles: [
              for (final r in state.roles)
                if (r.id == id) updated else r,
            ],
          ),
        );
      } else {
        await loadRoles();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteRole(String id) async {
    try {
      await _api.delete(ApiConstants.roleById(id));
      emit(
        state.copyWith(roles: state.roles.where((r) => r.id != id).toList()),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}
