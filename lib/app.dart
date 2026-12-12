import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/audit_logs/cubit/audit_logs_cubit.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/campaigns/cubit/campaigns_cubit.dart';
import 'features/categories/cubit/categories_cubit.dart';
import 'features/consent_dnd/cubit/consent_dnd_cubit.dart';
import 'features/contacts/cubit/contacts_cubit.dart';
import 'features/csv_import/cubit/csv_import_cubit.dart';
import 'features/dashboard/cubit/dashboard_cubit.dart';
import 'features/ivr_builder/cubit/ivr_builder_cubit.dart';
import 'features/live_monitoring/cubit/calling_monitor_cubit.dart';
import 'features/provider_settings/cubit/providers_cubit.dart';
import 'features/sms_management/cubit/sms_cubit.dart';
import 'features/staff_roles/cubit/staff_roles_cubit.dart';
import 'features/system_settings/cubit/system_settings_cubit.dart';
import 'features/voice_library/cubit/voice_library_cubit.dart';
import 'features/whatsapp_management/cubit/whatsapp_cubit.dart';
import 'utils/api_service.dart';
import 'utils/auth_session_store.dart';
import 'utils/socket_service.dart';

class RbsSmartCallingApp extends StatefulWidget {
  const RbsSmartCallingApp({
    super.key,
    this.apiService,
    this.socketService,
    this.sessionStore,
    this.initialSession,
  });

  final ApiService? apiService;
  final SocketService? socketService;
  final AuthSessionStore? sessionStore;
  final PersistedAuthSession? initialSession;

  @override
  State<RbsSmartCallingApp> createState() => _RbsSmartCallingAppState();
}

class _RbsSmartCallingAppState extends State<RbsSmartCallingApp> {
  late final ApiService _apiService;
  late final SocketService _socketService;
  late final AuthSessionStore _sessionStore;
  late final AuthCubit _authCubit;
  late final ContactsCubit _contactsCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ApiService();
    _socketService = widget.socketService ?? SocketService();
    _sessionStore = widget.sessionStore ?? InMemoryAuthSessionStore();
    _authCubit = AuthCubit(
      _apiService,
      sessionStore: _sessionStore,
      initialSession: widget.initialSession,
    );
    _apiService.onTokensUpdated = (accessToken, refreshToken) {
      _sessionStore.updateTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    };
    _apiService.onAuthExpired = () {
      _authCubit.logout();
    };
    if (_authCubit.state.isAuthenticated) {
      Future.microtask(() => _authCubit.refreshMe());
    }
    _contactsCubit = ContactsCubit(_apiService);
    _router = createAppRouter(_authCubit);
  }

  @override
  void dispose() {
    _router.dispose();
    _authCubit.close();
    _contactsCubit.close();
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiService>.value(value: _apiService),
        RepositoryProvider<SocketService>.value(value: _socketService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: _authCubit),
          BlocProvider<ContactsCubit>.value(value: _contactsCubit),
          BlocProvider<DashboardCubit>(
            create: (_) => DashboardCubit(_apiService)..checkHealth(),
          ),
          BlocProvider<CategoriesCubit>(
            create: (_) => CategoriesCubit(_apiService),
          ),
          BlocProvider<CsvImportCubit>(
            create: (_) => CsvImportCubit(_apiService, _contactsCubit),
          ),
          BlocProvider<VoiceLibraryCubit>(
            create: (_) => VoiceLibraryCubit(_apiService),
          ),
          BlocProvider<IvrBuilderCubit>(
            create: (_) => IvrBuilderCubit(_apiService),
          ),
          BlocProvider<CampaignsCubit>(
            create: (_) => CampaignsCubit(_apiService),
          ),
          BlocProvider<CallingMonitorCubit>(
            create: (_) => CallingMonitorCubit(_apiService, _socketService),
          ),
          BlocProvider<SmsCubit>(create: (_) => SmsCubit(_apiService)),
          BlocProvider<WhatsappCubit>(
            create: (_) => WhatsappCubit(_apiService),
          ),
          BlocProvider<ConsentDndCubit>(
            create: (_) => ConsentDndCubit(_apiService, _contactsCubit),
          ),
          BlocProvider<ProvidersCubit>(
            create: (_) => ProvidersCubit(_apiService),
          ),
          BlocProvider<StaffRolesCubit>(
            create: (_) => StaffRolesCubit(_apiService),
          ),
          BlocProvider<AuditLogsCubit>(
            create: (_) => AuditLogsCubit(_apiService),
          ),
          BlocProvider<SystemSettingsCubit>(
            create: (_) => SystemSettingsCubit(),
          ),
        ],
        child: MaterialApp.router(
          title: 'RideBiteStay Smart Calling Admin',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
