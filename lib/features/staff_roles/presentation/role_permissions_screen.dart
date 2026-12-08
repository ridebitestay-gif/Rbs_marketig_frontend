import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class RolePermissionsScreen extends ConsumerWidget {
  const RolePermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.watch(rolePermissionsProvider);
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
              'Control granular permissions for Admin, Manager, and Operator including Call Recording access.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/staff'),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back to Staff'),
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
                              Text(
                                role.name.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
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
                              onChanged: (_) {
                                ref
                                    .read(rolePermissionsProvider.notifier)
                                    .togglePermission(role, entry.key);
                                showAppSnackBar(
                                  context,
                                  'Updated "${entry.key}" for ${role.name.toUpperCase()}',
                                );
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
