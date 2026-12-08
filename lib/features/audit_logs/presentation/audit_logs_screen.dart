import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(auditLogsProvider);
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
              'Immutable activity trail of admin logins, CSV approvals, campaign controls, and compliance changes.',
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
              DataCell(StatusBadge(label: l.module, color: AppColors.primary)),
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
