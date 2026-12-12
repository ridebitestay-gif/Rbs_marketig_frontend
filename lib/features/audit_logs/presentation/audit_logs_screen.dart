import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/audit_logs_cubit.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<AuditLogsCubit>().loadLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuditLogsCubit>().state;
    final logs = state.items;
    final filtered = logs.where((l) {
      return _search.isEmpty ||
          l.actorName.toLowerCase().contains(_search.toLowerCase()) ||
          l.module.toLowerCase().contains(_search.toLowerCase()) ||
          l.action.toLowerCase().contains(_search.toLowerCase()) ||
          l.details.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Audit Logs',
          subtitle:
              'Immutable activity trail (GET /audit-logs?page=1&limit=50).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<AuditLogsCubit>().loadLogs(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by admin, module, action, or details...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        const SizedBox(height: 16),
        if (state.isLoading && logs.isEmpty)
          const LoadingStateWidget(message: 'Loading audit logs...')
        else if (state.errorMessage != null && logs.isEmpty)
          ErrorStateWidget(
            message: state.errorMessage!,
            onRetry: () => context.read<AuditLogsCubit>().loadLogs(),
          )
        else if (filtered.isEmpty)
          const EmptyStateWidget(
            icon: Icons.history_rounded,
            title: 'No audit events recorded',
            message:
                'Admin actions, campaign state changes, and role updates appear here.',
          )
        else
          ResponsivePaginatedCollection<AuditLogModel>(
            items: filtered,
            rowsPerPage: 8,
            columns: const [
              DataColumn(label: Text('Timestamp')),
              DataColumn(label: Text('Actor & Role')),
              DataColumn(label: Text('Module')),
              DataColumn(label: Text('Action')),
              DataColumn(label: Text('Details')),
            ],
            rowBuilder: (l) => DataRow(
              cells: [
                DataCell(Text(l.timestamp)),
                DataCell(Text('${l.actorName} (${l.actorRole})')),
                DataCell(
                  StatusBadge(label: l.module, color: AppColors.primary),
                ),
                DataCell(Text(l.action)),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      l.details,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
              ],
            ),
            mobileCardBuilder: (l) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      StatusBadge(label: l.module, color: AppColors.primary),
                      Text(
                        l.timestamp,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${l.action} — ${l.actorName} (${l.actorRole})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.details,
                    style: TextStyle(
                      fontSize: Responsive.isMobile(context) ? 12.5 : 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
