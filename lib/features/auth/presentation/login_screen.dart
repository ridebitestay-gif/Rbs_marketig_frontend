import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/admin_shell.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../../dashboard/cubit/dashboard_cubit.dart';
import '../../live_monitoring/cubit/calling_monitor_cubit.dart';
import '../../staff_roles/cubit/staff_roles_cubit.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isRegisterMode = false;
  AdminUserType _usertype = AdminUserType.admin;
  int? _selectedRoleId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<StaffRolesCubit>().loadRoles();
      }
    });
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final authCubit = context.read<AuthCubit>();
    final bool ok;
    if (_isRegisterMode) {
      ok = await authCubit.register(
        fullName: _fullNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        mobile: _mobileCtrl.text.trim().isEmpty
            ? null
            : _mobileCtrl.text.trim(),
        usertype: _usertype,
        roleId: _selectedRoleId,
      );
    } else {
      ok = await authCubit.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    }

    if (!mounted) return;
    final authState = authCubit.state;
    if (!ok || !authState.isAuthenticated) {
      showAppSnackBar(
        context,
        authState.errorMessage ?? 'Authentication failed',
        isError: true,
      );
      return;
    }

    context.read<DashboardCubit>().checkHealth();
    context.read<CategoriesCubit>().loadCategories();
    context.read<ContactsCubit>().loadContacts();
    context.read<CampaignsCubit>().loadCampaigns();
    context.read<CallingMonitorCubit>()
      ..loadCalls()
      ..loadResponses();

    showAppSnackBar(context, 'Welcome, ${authState.userName}');
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final authState = context.watch<AuthCubit>().state;
    final roles = context.watch<StaffRolesCubit>().state.roles;

    final loginForm = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'RBS Smart Calling',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            _isRegisterMode
                                ? 'Create Admin / Sub-Admin Account'
                                : 'Admin Control Center Sign In',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Sign In'),
                      icon: Icon(Icons.login_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Register'),
                      icon: Icon(Icons.person_add_alt_1_rounded, size: 17),
                    ),
                  ],
                  selected: {_isRegisterMode},
                  onSelectionChanged: (s) {
                    setState(() => _isRegisterMode = s.first);
                  },
                ),
                const SizedBox(height: 18),
                if (_isRegisterMode) ...[
                  TextFormField(
                    controller: _fullNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: Icon(Icons.person_outline, size: 20),
                    ),
                    validator: (val) {
                      if (_isRegisterMode &&
                          (val == null || val.trim().isEmpty)) {
                        return 'Full name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Work Email *',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                  validator: (val) {
                    if (val == null || !val.contains('@')) {
                      return 'Enter a valid work email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (_isRegisterMode) ...[
                  TextFormField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile (Optional)',
                      prefixIcon: Icon(Icons.phone_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AdminUserType>(
                    isExpanded: true,
                    initialValue: _usertype,
                    decoration: const InputDecoration(labelText: 'User Type'),
                    items: [
                      for (final u in AdminUserType.values)
                        DropdownMenuItem(
                          value: u,
                          child: Text('${u.displayName} (${u.apiValue})'),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _usertype = v);
                    },
                  ),
                  if (roles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      isExpanded: true,
                      initialValue: _selectedRoleId,
                      decoration: const InputDecoration(
                        labelText: 'Role (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Default Role'),
                        ),
                        for (final r in roles)
                          DropdownMenuItem(
                            value: int.tryParse(r.id),
                            child: Text(r.name),
                          ),
                      ],
                      onChanged: (v) => setState(() => _selectedRoleId = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password *',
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
                if (authState.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      authState.errorMessage!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                      : Icon(
                          _isRegisterMode
                              ? Icons.person_add_alt_1_rounded
                              : Icons.login_rounded,
                          size: 18,
                        ),
                  label: Text(
                    authState.isLoading
                        ? 'Please wait...'
                        : (_isRegisterMode
                              ? 'Register & Sign In'
                              : 'Sign In to Admin Panel'),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
