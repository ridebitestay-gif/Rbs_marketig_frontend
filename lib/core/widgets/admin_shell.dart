import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../responsive/responsive.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class SidebarNavItem {
  const SidebarNavItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.section,
  });

  final String label;
  final String route;
  final IconData icon;
  final String section;
}

const List<SidebarNavItem> kSidebarItems = [
  SidebarNavItem(
    label: 'Dashboard',
    route: '/dashboard',
    icon: Icons.dashboard_rounded,
    section: 'OVERVIEW',
  ),
  SidebarNavItem(
    label: 'Categories',
    route: '/categories',
    icon: Icons.category_rounded,
    section: 'AUDIENCE',
  ),
  SidebarNavItem(
    label: 'Contact Management',
    route: '/contacts',
    icon: Icons.contacts_rounded,
    section: 'AUDIENCE',
  ),
  SidebarNavItem(
    label: 'CSV Import',
    route: '/csv-import',
    icon: Icons.upload_file_rounded,
    section: 'AUDIENCE',
  ),
  SidebarNavItem(
    label: 'Campaign Management',
    route: '/campaigns',
    icon: Icons.campaign_rounded,
    section: 'CALLING ENGINE',
  ),
  SidebarNavItem(
    label: 'Voice Library',
    route: '/voice-library',
    icon: Icons.graphic_eq_rounded,
    section: 'CALLING ENGINE',
  ),
  SidebarNavItem(
    label: 'IVR Builder',
    route: '/ivr-builder',
    icon: Icons.account_tree_rounded,
    section: 'CALLING ENGINE',
  ),
  SidebarNavItem(
    label: 'Calling Scheduler',
    route: '/scheduler',
    icon: Icons.schedule_rounded,
    section: 'CALLING ENGINE',
  ),
  SidebarNavItem(
    label: 'Live Call Monitoring',
    route: '/live-monitor',
    icon: Icons.podcasts_rounded,
    section: 'OPERATIONS',
  ),
  SidebarNavItem(
    label: 'Call History',
    route: '/call-history',
    icon: Icons.history_rounded,
    section: 'OPERATIONS',
  ),
  SidebarNavItem(
    label: 'Response Management',
    route: '/responses',
    icon: Icons.question_answer_rounded,
    section: 'OPERATIONS',
  ),
  SidebarNavItem(
    label: 'SMS Management',
    route: '/sms',
    icon: Icons.sms_rounded,
    section: 'CHANNELS',
  ),
  SidebarNavItem(
    label: 'WhatsApp Management',
    route: '/whatsapp',
    icon: Icons.chat_rounded,
    section: 'CHANNELS',
  ),
  SidebarNavItem(
    label: 'Consent & DND',
    route: '/consent-dnd',
    icon: Icons.verified_user_rounded,
    section: 'COMPLIANCE & BI',
  ),
  SidebarNavItem(
    label: 'Call Reports',
    route: '/reports',
    icon: Icons.bar_chart_rounded,
    section: 'COMPLIANCE & BI',
  ),
  SidebarNavItem(
    label: 'Provider Settings',
    route: '/providers',
    icon: Icons.hub_rounded,
    section: 'ADMINISTRATION',
  ),
  SidebarNavItem(
    label: 'Staff & Roles',
    route: '/staff',
    icon: Icons.admin_panel_settings_rounded,
    section: 'ADMINISTRATION',
  ),
  SidebarNavItem(
    label: 'Audit Logs',
    route: '/audit-logs',
    icon: Icons.fact_check_rounded,
    section: 'ADMINISTRATION',
  ),
  SidebarNavItem(
    label: 'System Settings',
    route: '/settings',
    icon: Icons.settings_rounded,
    section: 'ADMINISTRATION',
  ),
];

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  bool _collapsed = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);
    final auth = ref.watch(authProvider);
    final settings = ref.watch(systemSettingsProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBg,
      drawer: isDesktop
          ? null
          : Drawer(
              width: 272,
              backgroundColor: AppColors.sidebarBg,
              child: SafeArea(
                child: _SidebarContent(
                  collapsed: false,
                  currentLocation: widget.currentLocation,
                  onNavigate: (route) {
                    Navigator.of(context).pop();
                    context.go(route);
                  },
                ),
              ),
            ),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isDesktop)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _collapsed ? 78 : 262,
                color: AppColors.sidebarBg,
                child: _SidebarContent(
                  collapsed: _collapsed,
                  currentLocation: widget.currentLocation,
                  onNavigate: (route) => context.go(route),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar
                  Container(
                    height: 62,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 20,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (!isDesktop)
                          IconButton(
                            tooltip: 'Open Navigation',
                            icon: const Icon(Icons.menu_rounded),
                            onPressed: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                          )
                        else
                          IconButton(
                            tooltip: _collapsed
                                ? 'Expand Sidebar'
                                : 'Collapse Sidebar',
                            icon: Icon(
                              _collapsed
                                  ? Icons.menu_open_rounded
                                  : Icons.menu_rounded,
                            ),
                            onPressed: () =>
                                setState(() => _collapsed = !_collapsed),
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _titleForRoute(widget.currentLocation),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (!isMobile)
                                const Text(
                                  'RideBiteStay Smart Communication & Campaign Control Center',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (settings.mockSimulationMode)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warningLight,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.warning.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.science_outlined,
                                  size: 14,
                                  color: AppColors.warning,
                                ),
                                if (!isMobile) ...[
                                  const SizedBox(width: 5),
                                  const Text(
                                    'Mock Sandbox',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.warning,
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
                              context.go('/roles');
                            } else if (value == 'settings') {
                              context.go('/settings');
                            } else if (value == 'logout') {
                              ref.read(authProvider.notifier).logout();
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
                                    '${auth.userEmail} • ${auth.role.name.toUpperCase()}',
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
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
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
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Main Scrollable Workspace
                  Expanded(
                    child: SingleChildScrollView(
                      padding: Responsive.pagePadding(context),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _titleForRoute(String loc) {
    if (loc.startsWith('/campaigns/create')) return 'Create Campaign Wizard';
    if (loc.startsWith('/campaigns/')) return 'Campaign Details';
    if (loc.startsWith('/csv-preview')) return 'CSV Preview & Validation';
    if (loc.startsWith('/voice-preview')) return 'Audio Recording Preview';
    if (loc.startsWith('/roles')) return 'Role & Permissions';
    for (final item in kSidebarItems) {
      if (loc.startsWith(item.route)) return item.label;
    }
    return 'RBS Smart Calling';
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.collapsed,
    required this.currentLocation,
    required this.onNavigate,
  });

  final bool collapsed;
  final String currentLocation;
  final void Function(String route) onNavigate;

  @override
  Widget build(BuildContext context) {
    String? lastSection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brand Header
        Container(
          height: 62,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 14 : 18),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.sidebarBorder)),
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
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
              if (!collapsed) ...[
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RBS SMART CALLING',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        'RideBiteStay Admin',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.sidebarTextMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            children: [
              for (final item in kSidebarItems) ...[
                if (!collapsed && item.section != lastSection) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 14, 10, 6),
                    child: Text(
                      item.section,
                      style: const TextStyle(
                        color: AppColors.sidebarTextMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                ],
                Builder(
                  builder: (_) {
                    lastSection = item.section;
                    final selected = _isSelected(item.route, currentLocation);
                    return Tooltip(
                      message: collapsed ? item.label : '',
                      child: InkWell(
                        onTap: () => onNavigate(item.route),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          padding: EdgeInsets.symmetric(
                            horizontal: collapsed ? 0 : 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.sidebarActive
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: selected
                                ? Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.45,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: collapsed
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              Icon(
                                item.icon,
                                size: 19,
                                color: selected
                                    ? Colors.white
                                    : AppColors.sidebarText,
                              ),
                              if (!collapsed) ...[
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : AppColors.sidebarText,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  bool _isSelected(String itemRoute, String currentLocation) {
    if (itemRoute == '/csv-import' &&
        currentLocation.startsWith('/csv-preview')) {
      return true;
    }
    if (itemRoute == '/voice-library' &&
        currentLocation.startsWith('/voice-preview')) {
      return true;
    }
    if (itemRoute == '/staff' && currentLocation.startsWith('/roles')) {
      return true;
    }
    return currentLocation == itemRoute ||
        currentLocation.startsWith('$itemRoute/');
  }
}
