import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/staff_roles_cubit.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final staff = context.watch<StaffRolesCubit>().state.staff;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Staff Management',
          subtitle:
              'Manage RideBiteStay admins (GET / POST /admins) and assigned RBAC roles.',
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
        ResponsivePaginatedCollection<StaffMemberModel>(
          items: staff,
          columns: const [
            DataColumn(label: Text('Team Member')),
            DataColumn(label: Text('Mobile')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('2FA')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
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
              DataCell(Text(m.mobile)),
              DataCell(
                StatusBadge(label: m.role.apiValue, color: AppColors.indigo),
              ),
              DataCell(
                StatusBadge(
                  label: m.twoFactorEnabled ? '2FA ON' : '2FA OFF',
                  color: m.twoFactorEnabled
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
              DataCell(
                Switch(
                  value: m.isActive,
                  onChanged: (_) {
                    context.read<StaffRolesCubit>().toggleActive(m.id);
                    showAppSnackBar(
                      context,
                      'Updated active status for ${m.fullName}',
                    );
                  },
                ),
              ),
              DataCell(
                IconButton(
                  tooltip: 'Edit Staff',
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  onPressed: () => _openStaffDialog(context, existing: m),
                ),
              ),
            ],
          ),
          mobileCardBuilder: (m) => SaasCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      m.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    StatusBadge(
                      label: m.role.apiValue,
                      color: AppColors.indigo,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${m.email} • ${m.mobile}'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: m.twoFactorEnabled ? '2FA ON' : '2FA OFF',
                      color: m.twoFactorEnabled
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openStaffDialog(context, existing: m),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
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

  Future<void> _openStaffDialog(
    BuildContext context, {
    StaffMemberModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.mobile ?? '+91');
    final passCtrl = TextEditingController(text: 'RbsStaff@2026');
    var role = existing?.role ?? StaffRole.operator;
    var twoFa = existing?.twoFactorEnabled ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Staff Member' : 'Edit Staff'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 460),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'full_name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'email *'),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Enter valid email'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'mobile'),
                    ),
                    if (existing == null) ...[
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'password *',
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    DropdownButtonFormField<StaffRole>(
                      isExpanded: true,
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: [
                        for (final r in StaffRole.values)
                          DropdownMenuItem(
                            value: r,
                            child: Text('${r.displayName} (${r.apiValue})'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => role = v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: twoFa,
                      onChanged: (v) => setDialogState(() => twoFa = v),
                      title: const Text('Require Two-Factor Auth (2FA)'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final roleId = switch (role) {
                  StaffRole.superAdmin => 1,
                  StaffRole.campaignManager => 2,
                  StaffRole.operator => 3,
                };
                if (existing == null) {
                  await context.read<StaffRolesCubit>().addStaff(
                    member: StaffMemberModel(
                      id: 'stf_${DateTime.now().millisecondsSinceEpoch}',
                      fullName: nameCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      mobile: phoneCtrl.text.trim(),
                      role: role,
                      roleId: roleId,
                      isActive: true,
                      twoFactorEnabled: twoFa,
                      lastLogin: 'Never (Invited)',
                    ),
                    password: passCtrl.text,
                  );
                  if (context.mounted) {
                    showAppSnackBar(context, 'Staff member added');
                  }
                } else {
                  context.read<StaffRolesCubit>().updateStaff(
                    existing.copyWith(
                      fullName: nameCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      mobile: phoneCtrl.text.trim(),
                      role: role,
                      roleId: roleId,
                      twoFactorEnabled: twoFa,
                    ),
                  );
                  showAppSnackBar(context, 'Staff member updated');
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Add Staff' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
