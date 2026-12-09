import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class StaffRolesState extends Equatable {
  const StaffRolesState({
    required this.staff,
    required this.permissions,
    required this.isLoading,
  });

  final List<StaffMemberModel> staff;
  final Map<StaffRole, Map<String, bool>> permissions;
  final bool isLoading;

  StaffRolesState copyWith({
    List<StaffMemberModel>? staff,
    Map<StaffRole, Map<String, bool>>? permissions,
    bool? isLoading,
  }) {
    return StaffRolesState(
      staff: staff ?? this.staff,
      permissions: permissions ?? this.permissions,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [staff, permissions, isLoading];
}

class StaffRolesCubit extends Cubit<StaffRolesState> {
  StaffRolesCubit(this._api)
    : super(
        const StaffRolesState(
          staff: DemoSeedData.staffMembers,
          permissions: {
            StaffRole.superAdmin: {
              'admins:read': true,
              'admins:write': true,
              'roles:read': true,
              'roles:write': true,
              'audit_logs:read': true,
              'campaigns:execute': true,
              'recordings:access': true,
              'csv:approve': true,
            },
            StaffRole.campaignManager: {
              'admins:read': true,
              'admins:write': false,
              'roles:read': true,
              'roles:write': false,
              'audit_logs:read': true,
              'campaigns:execute': true,
              'recordings:access': false,
              'csv:approve': true,
            },
            StaffRole.operator: {
              'admins:read': false,
              'admins:write': false,
              'roles:read': false,
              'roles:write': false,
              'audit_logs:read': false,
              'campaigns:execute': false,
              'recordings:access': false,
              'csv:approve': false,
            },
          },
          isLoading: false,
        ),
      );

  final ApiService _api;

  Future<void> loadAll() async {
    emit(state.copyWith(isLoading: true));
    try {
      final adminsData = await _api.get(
        ApiConstants.admins,
        queryParameters: {'page': 1, 'limit': 20},
      );
      final rawAdmins = adminsData is Map<String, dynamic>
          ? (adminsData['items'] as List<dynamic>? ?? [])
          : <dynamic>[];
      if (rawAdmins.isNotEmpty) {
        final parsed = rawAdmins
            .map((e) => StaffMemberModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(state.copyWith(staff: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> addStaff({
    required StaffMemberModel member,
    required String password,
  }) async {
    try {
      final data = await _api.post(
        ApiConstants.admins,
        data: {
          'role_id': member.roleId,
          'full_name': member.fullName,
          'email': member.email,
          if (member.mobile.isNotEmpty) 'mobile': member.mobile,
          'password': password,
        },
      );
      if (data is Map<String, dynamic>) {
        final created = StaffMemberModel.fromJson(data);
        emit(state.copyWith(staff: [created, ...state.staff]));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(staff: [member, ...state.staff]));
  }

  void updateStaff(StaffMemberModel updated) {
    emit(
      state.copyWith(
        staff: [
          for (final s in state.staff)
            if (s.id == updated.id) updated else s,
        ],
      ),
    );
  }

  void toggleActive(String id) {
    emit(
      state.copyWith(
        staff: [
          for (final s in state.staff)
            if (s.id == id) s.copyWith(isActive: !s.isActive) else s,
        ],
      ),
    );
  }

  Future<void> togglePermission(StaffRole role, String permission) async {
    final next = Map<StaffRole, Map<String, bool>>.from(state.permissions);
    final roleMap = Map<String, bool>.from(next[role] ?? {});
    roleMap[permission] = !(roleMap[permission] ?? false);
    next[role] = roleMap;
    emit(state.copyWith(permissions: next));

    try {
      final enabledPerms = roleMap.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();
      await _api.post(
        ApiConstants.roles,
        data: {
          'name': role.apiValue,
          'description': role.displayName,
          'permissions': enabledPerms,
        },
      );
    } catch (_) {}
  }
}
