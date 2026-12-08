import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audit_logs/presentation/audit_logs_screen.dart';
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
import '../state/app_state.dart';
import '../widgets/admin_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: auth.isAuthenticated ? '/dashboard' : '/login',
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';
      if (!auth.isAuthenticated && !isLoggingIn) {
        return '/login';
      }
      if (auth.isAuthenticated && isLoggingIn) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            AdminShell(currentLocation: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/contacts',
            builder: (context, state) => const ContactsScreen(),
          ),
          GoRoute(
            path: '/csv-import',
            builder: (context, state) => const CsvUploadWizardScreen(),
          ),
          GoRoute(
            path: '/csv-preview',
            builder: (context, state) => const CsvPreviewValidationScreen(),
          ),
          GoRoute(
            path: '/campaigns',
            builder: (context, state) => const CampaignListScreen(),
          ),
          GoRoute(
            path: '/campaigns/create',
            builder: (context, state) => const CreateCampaignWizardScreen(),
          ),
          GoRoute(
            path: '/campaigns/:id',
            builder: (context, state) => CampaignDetailsScreen(
              campaignId: state.pathParameters['id'] ?? '',
            ),
          ),
          GoRoute(
            path: '/voice-library',
            builder: (context, state) => const VoiceLibraryScreen(),
          ),
          GoRoute(
            path: '/voice-preview/:id',
            builder: (context, state) =>
                AudioPreviewScreen(voiceId: state.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: '/ivr-builder',
            builder: (context, state) => const IvrFlowBuilderScreen(),
          ),
          GoRoute(
            path: '/scheduler',
            builder: (context, state) => const CallingSchedulerScreen(),
          ),
          GoRoute(
            path: '/live-monitor',
            builder: (context, state) => const LiveCallMonitorScreen(),
          ),
          GoRoute(
            path: '/call-history',
            builder: (context, state) => const CallHistoryScreen(),
          ),
          GoRoute(
            path: '/responses',
            builder: (context, state) => const ResponseManagementScreen(),
          ),
          GoRoute(
            path: '/sms',
            builder: (context, state) => const SmsManagementScreen(),
          ),
          GoRoute(
            path: '/whatsapp',
            builder: (context, state) => const WhatsappManagementScreen(),
          ),
          GoRoute(
            path: '/consent-dnd',
            builder: (context, state) => const ConsentDndScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsAnalyticsScreen(),
          ),
          GoRoute(
            path: '/providers',
            builder: (context, state) => const ProviderConfigScreen(),
          ),
          GoRoute(
            path: '/staff',
            builder: (context, state) => const StaffManagementScreen(),
          ),
          GoRoute(
            path: '/roles',
            builder: (context, state) => const RolePermissionsScreen(),
          ),
          GoRoute(
            path: '/audit-logs',
            builder: (context, state) => const AuditLogsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SystemSettingsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.matchedLocation}')),
    ),
  );
});
