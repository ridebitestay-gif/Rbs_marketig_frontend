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
import '../../audit_logs/cubit/audit_logs_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/csv_import_cubit.dart';

class CsvPreviewValidationScreen extends StatefulWidget {
  const CsvPreviewValidationScreen({super.key});

  @override
  State<CsvPreviewValidationScreen> createState() =>
      _CsvPreviewValidationScreenState();
}

class _CsvPreviewValidationScreenState
    extends State<CsvPreviewValidationScreen> {
  String _filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CsvImportCubit>().state.session;

    if (session == null) {
      return EmptyStateWidget(
        icon: Icons.upload_file_outlined,
        title: 'No CSV file loaded',
        message: 'Start by selecting a CSV file in the CSV Upload Wizard.',
        actionLabel: 'Open CSV Wizard',
        onAction: () => context.push('/csv-import'),
      );
    }

    final rows = session.rows.where((r) {
      return switch (_filter) {
        'VALID' => r.validationState == CsvRowValidationState.valid,
        'ISSUES' => r.validationState != CsvRowValidationState.valid,
        _ => true,
      };
    }).toList();

    final cols = Responsive.gridColumns(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'CSV Preview & Validation',
          subtitle:
              '${session.fileName} • Category: ${session.categoryName} • POST /contacts/import/:id/approve',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back to Mapping'),
            ),
            ElevatedButton.icon(
              onPressed: session.isApproved || session.validCount == 0
                  ? null
                  : () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Approve & Import Valid Contacts',
                        message:
                            'Import ${session.validCount} verified contacts into ${session.categoryName}?',
                        confirmLabel: 'Approve & Import',
                      );
                      if (ok && context.mounted) {
                        final count = await context
                            .read<CsvImportCubit>()
                            .approveAndImportValidRows();
                        if (!context.mounted) return;
                        final auth = context.read<AuthCubit>().state;
                        context.read<AuditLogsCubit>().logLocal(
                          actorName: auth.userName,
                          actorRole: auth.role.apiValue,
                          module: 'contacts_import',
                          action:
                              'POST /contacts/import/${session.importId}/approve',
                          details:
                              'Approved & imported $count verified contacts',
                        );
                        showAppSnackBar(
                          context,
                          'Approved and imported $count verified contacts!',
                        );
                      }
                    },
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                session.isApproved
                    ? 'Imported (${session.validCount})'
                    : 'Approve & Import (${session.validCount})',
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 12.0;
            final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final stats = [
              _MiniStat(
                'Valid & Eligible',
                session.validCount,
                AppColors.success,
              ),
              _MiniStat(
                'Duplicates',
                session.duplicateCount,
                AppColors.warning,
              ),
              _MiniStat(
                'Invalid Phone',
                session.invalidCount,
                AppColors.danger,
              ),
              _MiniStat('DND / Opt-out', session.dndCount, AppColors.danger),
              _MiniStat(
                'No Consent',
                session.missingConsentCount,
                AppColors.purple,
              ),
            ];
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final s in stats)
                  SizedBox(
                    width: w,
                    child: SaasCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.count}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: s.color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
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
        const SizedBox(height: 14),
        SaasCard(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('All Rows (${session.rows.length})'),
                selected: _filter == 'ALL',
                onSelected: (_) => setState(() => _filter = 'ALL'),
              ),
              ChoiceChip(
                label: Text('Valid Only (${session.validCount})'),
                selected: _filter == 'VALID',
                onSelected: (_) => setState(() => _filter = 'VALID'),
              ),
              ChoiceChip(
                label: Text(
                  'Blocked / Invalid (${session.rows.length - session.validCount})',
                ),
                selected: _filter == 'ISSUES',
                onSelected: (_) => setState(() => _filter = 'ISSUES'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ResponsivePaginatedCollection<CsvPreviewRow>(
          items: rows,
          rowsPerPage: 8,
          columns: const [
            DataColumn(label: Text('#')),
            DataColumn(label: Text('Organization & Person')),
            DataColumn(label: Text('Mobile')),
            DataColumn(label: Text('Consent Proof')),
            DataColumn(label: Text('Validation Result')),
          ],
          rowBuilder: (r) => DataRow(
            cells: [
              DataCell(Text('${r.rowNumber}')),
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.organizationName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${r.contactPerson} • ${r.city}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(r.mobileNumber)),
              DataCell(Text(r.consentProof)),
              DataCell(_stateBadge(r)),
            ],
          ),
          mobileCardBuilder: (r) => SaasCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      'Row #${r.rowNumber} • ${r.organizationName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    _stateBadge(r),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${r.contactPerson} • ${r.mobileNumber} • ${r.city}'),
                const SizedBox(height: 4),
                Text(
                  r.reason,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stateBadge(CsvPreviewRow r) {
    final (color, label) = switch (r.validationState) {
      CsvRowValidationState.valid => (AppColors.success, 'VALID'),
      CsvRowValidationState.duplicate => (AppColors.warning, 'DUPLICATE'),
      CsvRowValidationState.invalidPhone => (AppColors.danger, 'INVALID PHONE'),
      CsvRowValidationState.dndBlocked => (AppColors.danger, 'DND BLOCKED'),
      CsvRowValidationState.missingConsent => (AppColors.purple, 'NO CONSENT'),
    };
    return Tooltip(
      message: r.reason,
      child: StatusBadge(label: label, color: color),
    );
  }
}

class _MiniStat {
  const _MiniStat(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;
}
