import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../../utils/auth_session_store.dart';

class AuthState extends Equatable {
  const AuthState({
    required this.isAuthenticated,
    required this.isLoading,
    required this.userName,
    required this.userEmail,
    required this.usertype,
    required this.roleName,
    this.errorMessage,
  });

  final bool isAuthenticated;
  final bool isLoading;
  final String userName;
  final String userEmail;
  final AdminUserType usertype;
  final String roleName;
  final String? errorMessage;

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? userName,
    String? userEmail,
    AdminUserType? usertype,
    String? roleName,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      usertype: usertype ?? this.usertype,
      roleName: roleName ?? this.roleName,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isAuthenticated,
    isLoading,
    userName,
    userEmail,
    usertype,
    roleName,
    errorMessage,
  ];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._api, {
    AuthSessionStore? sessionStore,
    PersistedAuthSession? initialSession,
  }) : _sessionStore = sessionStore ?? InMemoryAuthSessionStore(),
       super(_initialStateFrom(initialSession)) {
    final restored = initialSession ?? _sessionStore.readSession();
    if (restored != null && restored.accessToken.isNotEmpty) {
      _api.setTokens(
        accessToken: restored.accessToken,
        refreshToken: restored.refreshToken,
      );
      if (initialSession == null) {
        emit(_initialStateFrom(restored));
      }
    }
  }

  static AuthState _initialStateFrom(PersistedAuthSession? session) {
    if (session != null && session.accessToken.isNotEmpty) {
      return AuthState(
        isAuthenticated: true,
        isLoading: false,
        userName: session.userName,
        userEmail: session.userEmail,
        usertype: session.usertype,
        roleName: session.roleName,
      );
    }
    return const AuthState(
      isAuthenticated: false,
      isLoading: false,
      userName: '',
      userEmail: '',
      usertype: AdminUserType.admin,
      roleName: 'admin',
    );
  }

  final ApiService _api;
  final AuthSessionStore _sessionStore;

  Future<bool> login({required String email, required String password}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.post(
        ApiConstants.authLogin,
        data: {'email': email, 'password': password},
      );
      if (data is Map<String, dynamic>) {
        await _applyAuthPayload(data, fallbackEmail: email);
        return true;
      }
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Invalid response from server',
        ),
      );
      return false;
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? mobile,
    AdminUserType usertype = AdminUserType.admin,
    int? roleId,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.post(
        ApiConstants.authRegister,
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
        await _applyAuthPayload(data, fallbackEmail: email);
        return true;
      }
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Invalid response from server',
        ),
      );
      return false;
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      return false;
    }
  }

  Future<void> _applyAuthPayload(
    Map<String, dynamic> data, {
    required String fallbackEmail,
  }) async {
    final admin = data['admin'] as Map<String, dynamic>? ?? {};
    final access = data['accessToken']?.toString() ?? '';
    final refresh = data['refreshToken']?.toString();
    _api.setTokens(accessToken: access, refreshToken: refresh);

    final usertype = AdminUserType.fromApi(admin['usertype']?.toString());
    final roleObj = admin['role'];
    final roleName = roleObj is Map
        ? (roleObj['name']?.toString() ?? usertype.apiValue)
        : (roleObj?.toString() ?? usertype.apiValue);
    final userName = admin['full_name']?.toString() ?? 'Admin';
    final userEmail = admin['email']?.toString() ?? fallbackEmail;

    if (access.isNotEmpty) {
      await _sessionStore.saveSession(
        PersistedAuthSession(
          accessToken: access,
          refreshToken: refresh,
          userName: userName,
          userEmail: userEmail,
          usertype: usertype,
          roleName: roleName,
        ),
      );
    }

    emit(
      AuthState(
        isAuthenticated: true,
        isLoading: false,
        userName: userName,
        userEmail: userEmail,
        usertype: usertype,
        roleName: roleName,
      ),
    );
  }

  Future<void> refreshMe() async {
    if (!state.isAuthenticated) return;
    try {
      final data = await _api.get(ApiConstants.authMe);
      if (data is Map<String, dynamic>) {
        final usertype = AdminUserType.fromApi(data['usertype']?.toString());
        final roleObj = data['role'];
        final roleName = roleObj is Map
            ? (roleObj['name']?.toString() ?? usertype.apiValue)
            : (roleObj?.toString() ?? usertype.apiValue);
        final nextName = data['full_name']?.toString() ?? state.userName;
        final nextEmail = data['email']?.toString() ?? state.userEmail;

        emit(
          state.copyWith(
            userName: nextName,
            userEmail: nextEmail,
            usertype: usertype,
            roleName: roleName,
          ),
        );
        final access = _api.accessToken;
        if (access != null && access.isNotEmpty) {
          await _sessionStore.saveSession(
            PersistedAuthSession(
              accessToken: access,
              refreshToken: _api.refreshToken,
              userName: nextName,
              userEmail: nextEmail,
              usertype: usertype,
              roleName: roleName,
            ),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    _api.clearTokens();
    await _sessionStore.clearSession();
    emit(
      const AuthState(
        isAuthenticated: false,
        isLoading: false,
        userName: '',
        userEmail: '',
        usertype: AdminUserType.admin,
        roleName: 'admin',
      ),
    );
  }
}
