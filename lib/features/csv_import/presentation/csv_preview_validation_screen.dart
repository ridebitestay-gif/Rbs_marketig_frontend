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
    final csvState = context.watch<CsvImportCubit>().state;
    final session = csvState.session;

    if (session == null) {
      return EmptyStateWidget(
        icon: Icons.upload_file_outlined,
        title: 'No CSV upload session',
        message: 'Select and upload a .csv file in the CSV Upload Wizard.',
        actionLabel: 'Open CSV Wizard',
        onAction: () => context.push('/csv-import'),
      );
    }

    final rows = session.rows.where((r) {
      return switch (_filter) {
        'VALID' => r.validationState == CsvRowValidationState.valid,
        'ISSUES' => r.validationState == CsvRowValidationState.invalid,
        _ => true,
      };
    }).toList();

    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 3,
      desktop: 3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'CSV Preview & Validation',
          subtitle:
              '${session.fileName} • Category: ${session.categoryName} • POST /contacts/import/${session.importId}/approve',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back'),
            ),
            ElevatedButton.icon(
              onPressed:
                  session.isApproved ||
                      session.validCount == 0 ||
                      csvState.isApproving
                  ? null
                  : () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Approve & Import Valid Contacts',
                        message:
                            'Import ${session.validCount} validated contacts into ${session.categoryName}?',
                        confirmLabel: 'Approve & Import',
                      );
                      if (ok && context.mounted) {
                        final (count, err) = await context
                            .read<CsvImportCubit>()
                            .approveAndImportValidRows();
                        if (!context.mounted) return;
                        if (err != null) {
                          showAppSnackBar(context, err, isError: true);
                        } else {
                          showAppSnackBar(
                            context,
                            'Approved and imported $count verified contacts!',
                          );
                        }
                      }
                    },
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                session.isApproved
                    ? 'Imported (${session.validCount})'
                    : csvState.isApproving
                    ? 'Approving...'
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
              _MiniStat('Total Rows', session.totalRows, AppColors.primary),
              _MiniStat('Valid Rows', session.validCount, AppColors.success),
              _MiniStat('Invalid Rows', session.invalidCount, AppColors.danger),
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
        if (session.isApproved) ...[
          SaasCard(
            color: AppColors.successLight,
            borderColor: AppColors.success.withValues(alpha: 0.35),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Text(
                  'Contacts approved & saved! Next: Upload Voice Recording, link IVR Flow, and Create Campaign.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.push('/voice-library'),
                      icon: const Icon(Icons.graphic_eq_rounded, size: 17),
                      label: const Text('Voice Library'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/campaigns/create'),
                      icon: const Icon(Icons.campaign_rounded, size: 17),
                      label: const Text('Create Campaign'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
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
                label: Text('Valid (${session.validCount})'),
                selected: _filter == 'VALID',
                onSelected: (_) => setState(() => _filter = 'VALID'),
              ),
              ChoiceChip(
                label: Text('Invalid (${session.invalidCount})'),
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
            DataColumn(label: Text('Consent')),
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
              DataCell(Text(r.consentStatus.apiValue)),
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
    final isValid = r.validationState == CsvRowValidationState.valid;
    return Tooltip(
      message: r.reason,
      child: StatusBadge(
        label: isValid ? 'VALID' : 'INVALID',
        color: isValid ? AppColors.success : AppColors.danger,
      ),
    );
  }
}

class _MiniStat {
  const _MiniStat(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;
}
