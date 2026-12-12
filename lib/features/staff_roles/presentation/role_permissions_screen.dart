import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/staff_roles_cubit.dart';

class RolePermissionsScreen extends StatefulWidget {
  const RolePermissionsScreen({super.key});

  @override
  State<RolePermissionsScreen> createState() => _RolePermissionsScreenState();
}

class _RolePermissionsScreenState extends State<RolePermissionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<StaffRolesCubit>().loadRoles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StaffRolesCubit>().state;
    final roles = state.roles;
    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Role & Permissions Matrix (RBAC)',
          subtitle:
              'Manage backend roles & permissions (GET / POST / PUT / DELETE /roles).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.read<StaffRolesCubit>().loadRoles(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openRoleDialog(context),
              icon: const Icon(Icons.add_moderator_outlined, size: 18),
              label: const Text('Create Custom Role'),
            ),
          ],
        ),
        if (state.isLoading && roles.isEmpty)
          const LoadingStateWidget(message: 'Loading roles & permissions...')
        else if (state.errorMessage != null && roles.isEmpty)
          ErrorStateWidget(
            message: state.errorMessage!,
            onRetry: () => context.read<StaffRolesCubit>().loadRoles(),
          )
        else if (roles.isEmpty)
          EmptyStateWidget(
            icon: Icons.admin_panel_settings_outlined,
            title: 'No roles available',
            message: 'Create a custom RBAC role with permission scopes.',
            actionLabel: 'Create Role',
            onAction: () => _openRoleDialog(context),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 14.0;
              final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final role in roles)
                    SizedBox(
                      width: w,
                      child: SaasCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    role.name,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (role.isSystem)
                                  const StatusBadge(
                                    label: 'SYSTEM',
                                    color: AppColors.indigo,
                                  ),
                              ],
                            ),
                            if (role.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                role.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            const Divider(height: 1),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (role.isFullAccess ||
                                    role.permissions.contains('*'))
                                  const StatusBadge(
                                    label: 'FULL ACCESS (*)',
                                    color: AppColors.success,
                                  ),
                                if (role.permissions.isEmpty &&
                                    !role.isFullAccess)
                                  const Text(
                                    'No scoped permissions assigned',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  )
                                else
                                  for (final perm in role.permissions)
                                    Chip(
                                      label: Text(
                                        perm,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    ),
                              ],
                            ),
                            if (!role.isSystem) ...[
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _openRoleDialog(
                                      context,
                                      existing: role,
                                    ),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Edit'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _confirmDeleteRole(context, role),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 16,
                                      color: AppColors.danger,
                                    ),
                                    label: const Text(
                                      'Delete',
                                      style: TextStyle(color: AppColors.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Future<void> _confirmDeleteRole(BuildContext context, RoleModel role) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Role "${role.name}"?',
      message: 'This removes the custom role via DELETE /roles/${role.id}.',
      confirmLabel: 'Delete Role',
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    final err = await context.read<StaffRolesCubit>().deleteRole(role.id);
    if (!context.mounted) return;
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
    } else {
      showAppSnackBar(context, 'Deleted role "${role.name}"');
    }
  }

  Future<void> _openRoleDialog(
    BuildContext context, {
    RoleModel? existing,
  }) async {
    final cubit = context.read<StaffRolesCubit>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final permCtrl = TextEditingController(
      text: existing != null ? existing.permissions.join(', ') : '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Create Custom Role' : 'Edit Role'),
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
                      labelText: 'Role Name *',
                      hintText: 'e.g. compliance_reviewer',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: permCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Permissions (comma-separated)',
                      hintText: 'admins:read, audit_logs:read',
                    ),
                  ),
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
              final perms = permCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              final String? err;
              if (existing == null) {
                err = await cubit.createRole(
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim().isEmpty
                      ? null
                      : descCtrl.text.trim(),
                  permissions: perms,
                );
              } else {
                err = await cubit.updateRole(
                  id: existing.id,
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim().isEmpty
                      ? null
                      : descCtrl.text.trim(),
                  permissions: perms,
                );
              }
              if (!ctx.mounted) return;
              if (err != null) {
                showAppSnackBar(ctx, err, isError: true);
                return;
              }
              Navigator.of(ctx).pop();
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  existing == null
                      ? 'Created role "${nameCtrl.text.trim()}"'
                      : 'Updated role "${nameCtrl.text.trim()}"',
                );
              }
            },
            child: Text(existing == null ? 'Create Role' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}
