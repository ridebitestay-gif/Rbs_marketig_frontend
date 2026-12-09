import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/audit_logs/presentation/audit_logs_screen.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/calling_scheduler/presentation/calling_scheduler_screen.dart';
import '../../features/campaigns/presentation/campaign_details_screen.dart';
import '../../features/campaigns/presentation/campaign_list_screen.dart';
import '../../features/campaigns/presentation/create_campaign_wizard_screen.dart';
import '../../features/categories/presentation/categories_screen.dart';
import '../../features/consent_dnd/presentation/consent_dnd_screen.dart';
import '../../features/contacts/presentation/contacts_screen.dart';
import '../../features/csv_import/presentation/csv_preview_validation_screen.dart';
import '../../features/csv_import/presentation/csv_upload_wizard_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/ivr_builder/presentation/ivr_flow_builder_screen.dart';
import '../../features/live_monitoring/presentation/call_history_screen.dart';
import '../../features/live_monitoring/presentation/live_call_monitor_screen.dart';
import '../../features/provider_settings/presentation/provider_config_screen.dart';
import '../../features/reports/presentation/reports_analytics_screen.dart';
import '../../features/responses/presentation/response_management_screen.dart';
import '../../features/sms_management/presentation/sms_management_screen.dart';
import '../../features/staff_roles/presentation/role_permissions_screen.dart';
import '../../features/staff_roles/presentation/staff_management_screen.dart';
import '../../features/system_settings/presentation/system_settings_screen.dart';
import '../../features/voice_library/presentation/audio_preview_screen.dart';
import '../../features/voice_library/presentation/voice_library_screen.dart';
import '../../features/whatsapp_management/presentation/whatsapp_management_screen.dart';
import '../responsive/responsive.dart';
import '../widgets/admin_shell.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

Widget _shellPage(BuildContext context, String location, Widget child) {
  return AdminShell(
    currentLocation: location,
    child: SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: child,
        ),
      ),
    ),
  );
}

GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: authCubit.state.isAuthenticated ? '/dashboard' : '/login',
    refreshListenable: _GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final isAuthed = authCubit.state.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';
      if (!isAuthed && !isLoggingIn) {
        return '/login';
      }
      if (isAuthed && isLoggingIn) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) =>
            _shellPage(context, '/dashboard', const DashboardScreen()),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) =>
            _shellPage(context, '/categories', const CategoriesScreen()),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) =>
            _shellPage(context, '/contacts', const ContactsScreen()),
      ),
      GoRoute(
        path: '/csv-import',
        builder: (context, state) =>
            _shellPage(context, '/csv-import', const CsvUploadWizardScreen()),
      ),
      GoRoute(
        path: '/csv-preview',
        builder: (context, state) => _shellPage(
          context,
          '/csv-preview',
          const CsvPreviewValidationScreen(),
        ),
      ),
      GoRoute(
        path: '/campaigns',
        builder: (context, state) =>
            _shellPage(context, '/campaigns', const CampaignListScreen()),
      ),
      GoRoute(
        path: '/campaigns/create',
        builder: (context, state) => _shellPage(
          context,
          '/campaigns/create',
          const CreateCampaignWizardScreen(),
        ),
      ),
      GoRoute(
        path: '/campaigns/:id',
        builder: (context, state) => _shellPage(
          context,
          '/campaigns/${state.pathParameters['id'] ?? ''}',
          CampaignDetailsScreen(campaignId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/voice-library',
        builder: (context, state) =>
            _shellPage(context, '/voice-library', const VoiceLibraryScreen()),
      ),
      GoRoute(
        path: '/voice-preview/:id',
        builder: (context, state) => _shellPage(
          context,
          '/voice-preview/${state.pathParameters['id'] ?? ''}',
          AudioPreviewScreen(voiceId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/ivr-builder',
        builder: (context, state) =>
            _shellPage(context, '/ivr-builder', const IvrFlowBuilderScreen()),
      ),
      GoRoute(
        path: '/scheduler',
        builder: (context, state) =>
            _shellPage(context, '/scheduler', const CallingSchedulerScreen()),
      ),
      GoRoute(
        path: '/live-monitor',
        builder: (context, state) =>
            _shellPage(context, '/live-monitor', const LiveCallMonitorScreen()),
      ),
      GoRoute(
        path: '/call-history',
        builder: (context, state) =>
            _shellPage(context, '/call-history', const CallHistoryScreen()),
      ),
      GoRoute(
        path: '/responses',
        builder: (context, state) =>
            _shellPage(context, '/responses', const ResponseManagementScreen()),
      ),
      GoRoute(
        path: '/sms',
        builder: (context, state) =>
            _shellPage(context, '/sms', const SmsManagementScreen()),
      ),
      GoRoute(
        path: '/whatsapp',
        builder: (context, state) =>
            _shellPage(context, '/whatsapp', const WhatsappManagementScreen()),
      ),
      GoRoute(
        path: '/consent-dnd',
        builder: (context, state) =>
            _shellPage(context, '/consent-dnd', const ConsentDndScreen()),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) =>
            _shellPage(context, '/reports', const ReportsAnalyticsScreen()),
      ),
      GoRoute(
        path: '/providers',
        builder: (context, state) =>
            _shellPage(context, '/providers', const ProviderConfigScreen()),
      ),
      GoRoute(
        path: '/staff',
        builder: (context, state) =>
            _shellPage(context, '/staff', const StaffManagementScreen()),
      ),
      GoRoute(
        path: '/roles',
        builder: (context, state) =>
            _shellPage(context, '/roles', const RolePermissionsScreen()),
      ),
      GoRoute(
        path: '/audit-logs',
        builder: (context, state) =>
            _shellPage(context, '/audit-logs', const AuditLogsScreen()),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) =>
            _shellPage(context, '/settings', const SystemSettingsScreen()),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.matchedLocation}')),
    ),
  );
}
