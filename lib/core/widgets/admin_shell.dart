import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/dashboard/cubit/dashboard_cubit.dart';
import '../responsive/responsive.dart';
import '../theme/app_theme.dart';
import 'confirm_dialog.dart';

class ModuleBoxItem {
  const ModuleBoxItem({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    required this.accentColor,
    required this.section,
  });

  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final Color accentColor;
  final String section;
}

const List<ModuleBoxItem> kModuleBoxes = [
  ModuleBoxItem(
    title: 'Categories',
    subtitle: 'Hospitals, Hotels, Restaurants, Drivers',
    route: '/categories',
    icon: Icons.category_rounded,
    accentColor: AppColors.primary,
    section: 'AUDIENCE',
  ),
  ModuleBoxItem(
    title: 'Contact Management',
    subtitle: 'Search, consent proofs & contacts',
    route: '/contacts',
    icon: Icons.contacts_rounded,
    accentColor: AppColors.indigo,
    section: 'AUDIENCE',
  ),
  ModuleBoxItem(
    title: 'CSV Import',
    subtitle: 'Upload CSV, column map & validate',
    route: '/csv-import',
    icon: Icons.upload_file_rounded,
    accentColor: AppColors.info,
    section: 'AUDIENCE',
  ),
  ModuleBoxItem(
    title: 'Campaign Management',
    subtitle: 'Create, validate, start & pause',
    route: '/campaigns',
    icon: Icons.campaign_rounded,
    accentColor: AppColors.success,
    section: 'CALLING ENGINE',
  ),
  ModuleBoxItem(
    title: 'Voice Library',
    subtitle: 'Marathi audio upload & preview',
    route: '/voice-library',
    icon: Icons.graphic_eq_rounded,
    accentColor: AppColors.purple,
    section: 'CALLING ENGINE',
  ),
  ModuleBoxItem(
    title: 'IVR Builder',
    subtitle: 'DTMF Press 1, 2, 9 flow builder',
    route: '/ivr-builder',
    icon: Icons.account_tree_rounded,
    accentColor: AppColors.primary,
    section: 'CALLING ENGINE',
  ),
  ModuleBoxItem(
    title: 'Calling Scheduler',
    subtitle: 'Time windows, CPS & retry limits',
    route: '/scheduler',
    icon: Icons.schedule_rounded,
    accentColor: AppColors.warning,
    section: 'CALLING ENGINE',
  ),
  ModuleBoxItem(
    title: 'Live Call Monitoring',
    subtitle: 'Socket.IO real-time call stream',
    route: '/live-monitor',
    icon: Icons.podcasts_rounded,
    accentColor: AppColors.success,
    section: 'OPERATIONS',
  ),
  ModuleBoxItem(
    title: 'Call History',
    subtitle: 'Attempts, durations & recordings',
    route: '/call-history',
    icon: Icons.history_rounded,
    accentColor: AppColors.info,
    section: 'OPERATIONS',
  ),
  ModuleBoxItem(
    title: 'Response Management',
    subtitle: 'Interested, Callback & Opt-outs',
    route: '/responses',
    icon: Icons.question_answer_rounded,
    accentColor: AppColors.indigo,
    section: 'OPERATIONS',
  ),
  ModuleBoxItem(
    title: 'SMS Management',
    subtitle: 'DLT templates, triggers & logs',
    route: '/sms',
    icon: Icons.sms_rounded,
    accentColor: AppColors.primary,
    section: 'CHANNELS',
  ),
  ModuleBoxItem(
    title: 'WhatsApp Management',
    subtitle: 'Official BSP templates & status',
    route: '/whatsapp',
    icon: Icons.chat_rounded,
    accentColor: AppColors.success,
    section: 'CHANNELS',
  ),
  ModuleBoxItem(
    title: 'Consent & DND',
    subtitle: 'Opt-in records & suppression list',
    route: '/consent-dnd',
    icon: Icons.verified_user_rounded,
    accentColor: AppColors.danger,
    section: 'COMPLIANCE & BI',
  ),
  ModuleBoxItem(
    title: 'Call Reports',
    subtitle: 'Analytics & demo CSV export',
    route: '/reports',
    icon: Icons.bar_chart_rounded,
    accentColor: AppColors.purple,
    section: 'COMPLIANCE & BI',
  ),
  ModuleBoxItem(
    title: 'Provider Settings',
    subtitle: 'Telephony, SMS & BSP adapters',
    route: '/providers',
    icon: Icons.hub_rounded,
    accentColor: AppColors.warning,
    section: 'ADMINISTRATION',
  ),
  ModuleBoxItem(
    title: 'Staff & Roles',
    subtitle: 'Team accounts & RBAC matrix',
    route: '/staff',
    icon: Icons.admin_panel_settings_rounded,
    accentColor: AppColors.indigo,
    section: 'ADMINISTRATION',
  ),
  ModuleBoxItem(
    title: 'Audit Logs',
    subtitle: 'Admin actions & compliance trail',
    route: '/audit-logs',
    icon: Icons.fact_check_rounded,
    accentColor: AppColors.textSecondary,
    section: 'ADMINISTRATION',
  ),
  ModuleBoxItem(
    title: 'System Settings',
    subtitle: 'Calling windows & guardrails',
    route: '/settings',
    icon: Icons.settings_rounded,
    accentColor: AppColors.primaryDark,
    section: 'ADMINISTRATION',
  ),
];

Future<void> showAppExitDialog(BuildContext context) async {
  final shouldExit = await showConfirmDialog(
    context,
    title: 'Exit RideBiteStay App?',
    message: 'Do you want to exit RideBiteStay Smart Calling?',
    confirmLabel: 'Exit App',
    isDanger: true,
  );
  if (shouldExit) {
    await SystemNavigator.pop();
  }
}

/// Drawer-free TopBar + Responsive Scrollable Workspace with automatic Back stack support
/// and Root Exit Confirmation Popup.
class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final auth = context.watch<AuthCubit>().state;
    final health = context.watch<DashboardCubit>().state.health;
    final router = GoRouter.of(context);

    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final activePath = router.routerDelegate.currentConfiguration.uri.path;
        final canPopRoute = router.canPop();
        final isRootDashboard = activePath == '/dashboard' && !canPopRoute;

        return PopScope(
          canPop: !isRootDashboard,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isRootDashboard) {
              showAppExitDialog(context);
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBg,
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Clean Top Header (No Drawer!)
                  Container(
                    height: 62,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 20,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.sidebarBg,
                      border: Border(
                        bottom: BorderSide(color: AppColors.sidebarBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (canPopRoute || activePath != '/dashboard')
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () {
                              if (router.canPop()) {
                                router.pop();
                              } else {
                                router.go('/dashboard');
                              }
                            },
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                          )
                        else
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
                              ),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.phone_in_talk_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _titleForRoute(
                                  activePath.isEmpty
                                      ? currentLocation
                                      : activePath,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              if (!isMobile)
                                const Text(
                                  'RideBiteStay Smart Communication & Campaign Control Center',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.sidebarText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Live Backend / Mock Sandbox Indicator
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: health.isBackendReachable
                                ? AppColors.success.withValues(alpha: 0.18)
                                : AppColors.warning.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: health.isBackendReachable
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                health.isBackendReachable
                                    ? Icons.cloud_done_outlined
                                    : Icons.science_outlined,
                                size: 14,
                                color: health.isBackendReachable
                                    ? const Color(0xFF86EFAC)
                                    : const Color(0xFFFCD34D),
                              ),
                              if (!isMobile) ...[
                                const SizedBox(width: 5),
                                Text(
                                  health.isBackendReachable
                                      ? 'API Connected (${health.providerMode})'
                                      : 'Backend Offline',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: health.isBackendReachable
                                        ? const Color(0xFF86EFAC)
                                        : const Color(0xFFFCD34D),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        PopupMenuButton<String>(
                          tooltip: 'Account Menu',
                          offset: const Offset(0, 44),
                          onSelected: (value) {
                            if (value == 'roles') {
                              context.push('/roles');
                            } else if (value == 'settings') {
                              context.push('/settings');
                            } else if (value == 'logout') {
                              context.read<AuthCubit>().logout();
                              context.go('/login');
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem<String>(
                              enabled: false,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    auth.userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${auth.userEmail} • ${auth.usertype.apiValue} (${auth.roleName})',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'roles',
                              child: Row(
                                children: [
                                  Icon(Icons.security_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text('Role & Permissions'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'settings',
                              child: Row(
                                children: [
                                  Icon(Icons.settings_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('System Settings'),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Logout',
                                    style: TextStyle(color: AppColors.danger),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sidebarSurface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.sidebarBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    auth.userName.isNotEmpty
                                        ? auth.userName[0].toUpperCase()
                                        : 'A',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (!isMobile) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    auth.userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _titleForRoute(String loc) {
    if (loc == '/dashboard') return 'RBS Smart Calling';
    if (loc.startsWith('/campaigns/create')) return 'Create Campaign Wizard';
    if (loc.startsWith('/campaigns/')) return 'Campaign Details';
    if (loc.startsWith('/csv-preview')) return 'CSV Preview & Validation';
    if (loc.startsWith('/voice-preview')) return 'Audio Recording Preview';
    if (loc.startsWith('/roles')) return 'Role & Permissions';
    for (final item in kModuleBoxes) {
      if (loc.startsWith(item.route)) return item.title;
    }
    return 'RBS Smart Calling';
  }
}
