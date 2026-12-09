import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class AuthState extends Equatable {
  const AuthState({
    required this.isAuthenticated,
    required this.isLoading,
    required this.userName,
    required this.userEmail,
    required this.role,
    required this.usingLiveApi,
    this.errorMessage,
  });

  final bool isAuthenticated;
  final bool isLoading;
  final String userName;
  final String userEmail;
  final StaffRole role;
  final bool usingLiveApi;
  final String? errorMessage;

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? userName,
    String? userEmail,
    StaffRole? role,
    bool? usingLiveApi,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      role: role ?? this.role,
      usingLiveApi: usingLiveApi ?? this.usingLiveApi,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isAuthenticated,
    isLoading,
    userName,
    userEmail,
    role,
    usingLiveApi,
    errorMessage,
  ];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._api)
    : super(
        const AuthState(
          isAuthenticated: false,
          isLoading: false,
          userName: 'Aarav Kulkarni',
          userEmail: 'admin@ridebitestay.in',
          role: StaffRole.superAdmin,
          usingLiveApi: false,
        ),
      );

  final ApiService _api;

  Future<void> login({
    required String email,
    required String password,
    required StaffRole fallbackRole,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.post(
        ApiConstants.authLogin,
        data: {'email': email, 'password': password},
      );
      if (data is Map<String, dynamic>) {
        final admin = data['admin'] as Map<String, dynamic>? ?? {};
        final access = data['accessToken']?.toString();
        final refresh = data['refreshToken']?.toString();
        _api.setTokens(accessToken: access, refreshToken: refresh);
        final roleValue = admin['role'] is Map
            ? (admin['role']['name']?.toString())
            : admin['role']?.toString();
        emit(
          AuthState(
            isAuthenticated: true,
            isLoading: false,
            userName: admin['full_name']?.toString() ?? 'Admin',
            userEmail: admin['email']?.toString() ?? email,
            role: StaffRole.fromApi(roleValue),
            usingLiveApi: true,
          ),
        );
        return;
      }
    } on ApiException catch (e) {
      if (!e.isNetworkError) {
        emit(state.copyWith(isLoading: false, errorMessage: e.message));
        return;
      }
      // Network unreachable -> clean fallback to local mock sandbox mode
    } catch (_) {}

    final demoName = switch (fallbackRole) {
      StaffRole.superAdmin => 'Aarav Kulkarni',
      StaffRole.campaignManager => 'Priya Deshpande',
      StaffRole.operator => 'Omkar Jadhav',
    };
    emit(
      AuthState(
        isAuthenticated: true,
        isLoading: false,
        userName: demoName,
        userEmail: email,
        role: fallbackRole,
        usingLiveApi: false,
      ),
    );
  }

  Future<void> refreshMe() async {
    try {
      final data = await _api.get(ApiConstants.authMe);
      if (data is Map<String, dynamic>) {
        final roleValue = data['role'] is Map
            ? data['role']['name']?.toString()
            : data['role']?.toString();
        emit(
          state.copyWith(
            userName: data['full_name']?.toString(),
            userEmail: data['email']?.toString(),
            role: StaffRole.fromApi(roleValue),
            usingLiveApi: true,
          ),
        );
      }
    } catch (_) {}
  }

  void logout() {
    _api.clearTokens();
    emit(state.copyWith(isAuthenticated: false, usingLiveApi: false));
  }
}
