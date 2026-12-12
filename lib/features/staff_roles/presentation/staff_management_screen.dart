import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/staff_roles_cubit.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<StaffRolesCubit>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StaffRolesCubit>().state;
    final staff = state.staff;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Staff Management',
          subtitle:
              'Manage RideBiteStay admins & sub-admins (GET / POST /admins) and assigned RBAC roles.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<StaffRolesCubit>().loadAll(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/roles'),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('Role & Permissions'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openStaffDialog(context),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add Staff Member'),
            ),
          ],
        ),
        if (state.isLoading && staff.isEmpty)
          const LoadingStateWidget(message: 'Loading staff directory...')
        else if (state.errorMessage != null && staff.isEmpty)
          ErrorStateWidget(
            message: state.errorMessage!,
            onRetry: () => context.read<StaffRolesCubit>().loadAll(),
          )
        else if (staff.isEmpty)
          EmptyStateWidget(
            icon: Icons.people_outline_rounded,
            title: 'No staff accounts found',
            message:
                'Add an Admin or Sub-Admin account to delegate campaign & compliance operations.',
            actionLabel: 'Add Staff Member',
            onAction: () => _openStaffDialog(context),
          )
        else
          ResponsivePaginatedCollection<StaffMemberModel>(
            items: staff,
            columns: const [
              DataColumn(label: Text('Team Member')),
              DataColumn(label: Text('Mobile')),
              DataColumn(label: Text('User Type')),
              DataColumn(label: Text('Role')),
              DataColumn(label: Text('Status')),
            ],
            rowBuilder: (m) => DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        m.email,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(Text(m.mobile.isEmpty ? '—' : m.mobile)),
                DataCell(
                  StatusBadge(
                    label: m.usertype.apiValue,
                    color: m.usertype == AdminUserType.admin
                        ? AppColors.primary
                        : AppColors.indigo,
                  ),
                ),
                DataCell(StatusBadge(label: m.roleName, color: AppColors.info)),
                DataCell(
                  StatusBadge(
                    label: m.isActive ? 'ACTIVE' : 'INACTIVE',
                    color: m.isActive ? AppColors.success : AppColors.textMuted,
                  ),
                ),
              ],
            ),
            mobileCardBuilder: (m) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      StatusBadge(
                        label: m.usertype.apiValue,
                        color: m.usertype == AdminUserType.admin
                            ? AppColors.primary
                            : AppColors.indigo,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${m.email}${m.mobile.isNotEmpty ? ' • ${m.mobile}' : ''}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusBadge(
                        label: 'Role: ${m.roleName}',
                        color: AppColors.info,
                      ),
                      StatusBadge(
                        label: m.isActive ? 'ACTIVE' : 'INACTIVE',
                        color: m.isActive
                            ? AppColors.success
                            : AppColors.textMuted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openStaffDialog(BuildContext context) async {
    final cubit = context.read<StaffRolesCubit>();
    if (cubit.state.roles.isEmpty) {
      await cubit.loadRoles();
    }
    if (!context.mounted) return;

    final roles = cubit.state.roles;
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final mobileCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    var usertype = AdminUserType.subAdmin;
    int? selectedRoleId = roles.isNotEmpty
        ? int.tryParse(roles.first.id)
        : null;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Staff Member'),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.dialogWidth(ctx, maxWidth: 440),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Work Email *',
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Enter valid email'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: mobileCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number (Optional)',
                        hintText: '+91XXXXXXXXXX',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password *',
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Minimum 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AdminUserType>(
                      initialValue: usertype,
                      decoration: const InputDecoration(
                        labelText: 'User Type *',
                      ),
                      items: [
                        for (final u in AdminUserType.values)
                          DropdownMenuItem(
                            value: u,
                            child: Text('${u.displayName} (${u.apiValue})'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => usertype = v);
                      },
                    ),
                    if (roles.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: selectedRoleId,
                        decoration: const InputDecoration(
                          labelText: 'RBAC Role',
                        ),
                        items: [
                          for (final r in roles)
                            if (int.tryParse(r.id) != null)
                              DropdownMenuItem(
                                value: int.parse(r.id),
                                child: Text(r.name),
                              ),
                        ],
                        onChanged: (v) =>
                            setDialogState(() => selectedRoleId = v),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final err = await cubit.addStaff(
                  fullName: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passwordCtrl.text,
                  mobile: mobileCtrl.text.trim().isEmpty
                      ? null
                      : mobileCtrl.text.trim(),
                  usertype: usertype,
                  roleId: selectedRoleId,
                );
                if (!ctx.mounted) return;
                if (err != null) {
                  showAppSnackBar(ctx, err, isError: true);
                  return;
                }
                Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    'Created staff account for ${nameCtrl.text.trim()}',
                  );
                }
              },
              child: const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}
