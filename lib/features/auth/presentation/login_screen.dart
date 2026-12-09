import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/admin_shell.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../audit_logs/cubit/audit_logs_cubit.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../../dashboard/cubit/dashboard_cubit.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'admin@ridebitestay.in');
  final _passwordCtrl = TextEditingController(text: 'RbsDemo@2026');
  final _otpCtrl = TextEditingController(text: '482910');
  bool _obscurePassword = true;
  bool _useTwoFactor = true;
  StaffRole _selectedRole = StaffRole.superAdmin;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final authCubit = context.read<AuthCubit>();
    await authCubit.login(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fallbackRole: _selectedRole,
    );
    if (!mounted) return;
    final authState = authCubit.state;
    if (authState.errorMessage != null && !authState.isAuthenticated) {
      showAppSnackBar(context, authState.errorMessage!, isError: true);
      return;
    }

    context.read<DashboardCubit>().checkHealth();
    context.read<CategoriesCubit>().loadCategories();
    context.read<ContactsCubit>().loadContacts();
    context.read<CampaignsCubit>().loadCampaigns();
    context.read<AuditLogsCubit>().logLocal(
      actorName: authState.userName,
      actorRole: authState.role.apiValue,
      module: 'auth',
      action: 'POST /auth/login',
      details: authState.usingLiveApi
          ? 'Authenticated via live backend'
          : 'Authenticated in local mock sandbox mode',
    );

    showAppSnackBar(
      context,
      authState.usingLiveApi
          ? 'Signed in as ${authState.userName} (Live API)'
          : 'Signed in as ${authState.userName} (Mock Sandbox)',
    );
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final authState = context.watch<AuthCubit>().state;

    final loginForm = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.phone_in_talk_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RBS Smart Calling',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Admin Control Center Sign In',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Role Preset (Fallback / Demo)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final role in StaffRole.values)
                      ChoiceChip(
                        label: Text(role.displayName),
                        selected: _selectedRole == role,
                        onSelected: (_) {
                          setState(() {
                            _selectedRole = role;
                            _emailCtrl.text = switch (role) {
                              StaffRole.superAdmin => 'admin@ridebitestay.in',
                              StaffRole.campaignManager =>
                                'priya.mgr@ridebitestay.in',
                              StaffRole.operator => 'omkar.ops@ridebitestay.in',
                            };
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Work Email',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                  validator: (val) {
                    if (val == null || !val.contains('@')) {
                      return 'Enter a valid work email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.length < 6) {
                      return 'Minimum 6 characters required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _useTwoFactor,
                  onChanged: (v) => setState(() => _useTwoFactor = v),
                  title: const Text(
                    'Require 2FA Verification',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Simulated TOTP verification for admin safety',
                    style: TextStyle(fontSize: 11.5),
                  ),
                ),
                if (_useTwoFactor) ...[
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '6-Digit 2FA Code (Demo)',
                      prefixIcon: Icon(Icons.security_outlined, size: 20),
                    ),
                    validator: (val) {
                      if (_useTwoFactor && (val == null || val.length != 6)) {
                        return 'Enter 6-digit demo OTP';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: authState.isLoading ? null : _submit,
                  icon: authState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.login_rounded, size: 18),
                  label: Text(
                    authState.isLoading
                        ? 'Signing In...'
                        : 'Sign In to Admin Panel',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: AppColors.info),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Connects to POST /api/v1/auth/login when backend is running, or automatically uses Mock Sandbox offline.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          showAppExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: SafeArea(
          child: isDesktop
              ? Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Container(
                        color: AppColors.sidebarBg,
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sidebarActive,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'RIDEBITESTAY PLATFORM',
                                style: TextStyle(
                                  color: Color(0xFF93C5FD),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Smart Communication &\nCampaign Management',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Manage partner outreach across Hospitals, Hotels, Restaurants, and Drivers with TRAI-aligned consent scrubbing, IVR flows, DLT SMS, and WhatsApp BSP orchestration.',
                              style: TextStyle(
                                color: AppColors.sidebarText,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 30),
                            const Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _FeatureChip(
                                  icon: Icons.verified_user_outlined,
                                  label: 'Consent & DND Scrubbing',
                                ),
                                _FeatureChip(
                                  icon: Icons.account_tree_outlined,
                                  label: 'Marathi IVR Builder',
                                ),
                                _FeatureChip(
                                  icon: Icons.sms_outlined,
                                  label: 'Event-Based DLT SMS',
                                ),
                                _FeatureChip(
                                  icon: Icons.chat_outlined,
                                  label: 'Official WhatsApp BSP',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: loginForm,
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: loginForm,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sidebarSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.sidebarBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF93C5FD)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
