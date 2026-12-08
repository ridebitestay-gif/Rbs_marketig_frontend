import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';

class StaffManagementScreen extends ConsumerWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Staff Management',
          subtitle:
              'Manage RideBiteStay internal team accounts, 2FA security, and assigned RBAC roles.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/roles'),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('Role & Permissions'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openStaffDialog(context, ref),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add Staff Member'),
            ),
          ],
        ),
        ResponsivePaginatedCollection<StaffMemberModel>(
          items: staff,
          columns: const [
            DataColumn(label: Text('Team Member')),
            DataColumn(label: Text('Phone')),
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
                      m.name,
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
              DataCell(Text(m.phone)),
              DataCell(
                StatusBadge(
                  label: m.role.name.toUpperCase(),
                  color: AppColors.indigo,
                ),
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
                    ref.read(staffProvider.notifier).toggleActive(m.id);
                    showAppSnackBar(
                      context,
                      'Updated active status for ${m.name}',
                    );
                  },
                ),
              ),
              DataCell(
                IconButton(
                  tooltip: 'Edit Staff',
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  onPressed: () => _openStaffDialog(context, ref, existing: m),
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
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    StatusBadge(
                      label: m.role.name.toUpperCase(),
                      color: AppColors.indigo,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${m.email} • ${m.phone}'),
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
                      onPressed: () =>
                          _openStaffDialog(context, ref, existing: m),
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
    BuildContext context,
    WidgetRef ref, {
    StaffMemberModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '+91');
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
                        labelText: 'Full Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'Email *'),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Enter valid email'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone *'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<StaffRole>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: [
                        for (final r in StaffRole.values)
                          DropdownMenuItem(
                            value: r,
                            child: Text(r.name.toUpperCase()),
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
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (existing == null) {
                  ref
                      .read(staffProvider.notifier)
                      .addStaff(
                        StaffMemberModel(
                          id: 'stf_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          role: role,
                          isActive: true,
                          twoFactorEnabled: twoFa,
                          lastLogin: 'Never (Invited)',
                        ),
                      );
                  showAppSnackBar(context, 'Staff member added');
                } else {
                  ref
                      .read(staffProvider.notifier)
                      .updateStaff(
                        existing.copyWith(
                          name: nameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          role: role,
                          twoFactorEnabled: twoFa,
                        ),
                      );
                  showAppSnackBar(context, 'Staff member updated');
                }
                Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Add Staff' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
