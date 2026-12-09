import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/staff_roles_cubit.dart';

class RolePermissionsScreen extends StatelessWidget {
  const RolePermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final matrix = context.watch<StaffRolesCubit>().state.permissions;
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
              'Control backend permission_key matrix for super_admin, campaign_manager, and operator (GET / POST /roles).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back'),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final role in StaffRole.values)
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
                                  '${role.displayName} (${role.apiValue})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(height: 1),
                          const SizedBox(height: 6),
                          for (final entry
                              in (matrix[role] ?? <String, bool>{}).entries)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: entry.value,
                              onChanged: (_) async {
                                await context
                                    .read<StaffRolesCubit>()
                                    .togglePermission(role, entry.key);
                                if (context.mounted) {
                                  showAppSnackBar(
                                    context,
                                    'Updated "${entry.key}" for ${role.apiValue}',
                                  );
                                }
                              },
                              title: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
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
}
