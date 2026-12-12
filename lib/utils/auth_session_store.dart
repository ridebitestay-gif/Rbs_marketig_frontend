import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/app_models.dart';

/// Persisted authentication snapshot stored across browser refreshes & app restarts.
class PersistedAuthSession {
  const PersistedAuthSession({
    required this.accessToken,
    this.refreshToken,
    required this.userName,
    required this.userEmail,
    required this.usertype,
    required this.roleName,
  });

  final String accessToken;
  final String? refreshToken;
  final String userName;
  final String userEmail;
  final AdminUserType usertype;
  final String roleName;

  PersistedAuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    String? userName,
    String? userEmail,
    AdminUserType? usertype,
    String? roleName,
  }) {
    return PersistedAuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      usertype: usertype ?? this.usertype,
      roleName: roleName ?? this.roleName,
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'userName': userName,
    'userEmail': userEmail,
    'usertype': usertype.apiValue,
    'roleName': roleName,
  };

  factory PersistedAuthSession.fromJson(Map<String, dynamic> json) {
    return PersistedAuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString(),
      userName: json['userName']?.toString() ?? 'Admin',
      userEmail: json['userEmail']?.toString() ?? '',
      usertype: AdminUserType.fromApi(json['usertype']?.toString()),
      roleName: json['roleName']?.toString() ?? 'admin',
    );
  }
}

abstract class AuthSessionStore {
  PersistedAuthSession? readSession();
  Future<void> saveSession(PersistedAuthSession session);
  Future<void> updateTokens({
    required String accessToken,
    String? refreshToken,
  });
  Future<void> clearSession();
}

class SharedPrefsAuthSessionStore implements AuthSessionStore {
  SharedPrefsAuthSessionStore(this._prefs);

  static const _sessionKey = 'rbs_auth_session_v1';
  final SharedPreferences _prefs;

  static Future<SharedPrefsAuthSessionStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPrefsAuthSessionStore(prefs);
  }

  @override
  PersistedAuthSession? readSession() {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final session = PersistedAuthSession.fromJson(decoded);
        if (session.accessToken.isNotEmpty) {
          return session;
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> saveSession(PersistedAuthSession session) async {
    await _prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  @override
  Future<void> updateTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    final current = readSession();
    if (current == null) return;
    await saveSession(
      current.copyWith(accessToken: accessToken, refreshToken: refreshToken),
    );
  }

  @override
  Future<void> clearSession() async {
    await _prefs.remove(_sessionKey);
  }
}

class InMemoryAuthSessionStore implements AuthSessionStore {
  InMemoryAuthSessionStore([this._session]);

  PersistedAuthSession? _session;

  @override
  PersistedAuthSession? readSession() => _session;

  @override
  Future<void> saveSession(PersistedAuthSession session) async {
    _session = session;
  }

  @override
  Future<void> updateTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    final current = _session;
    if (current == null) return;
    _session = current.copyWith(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<void> clearSession() async {
    _session = null;
  }
}
