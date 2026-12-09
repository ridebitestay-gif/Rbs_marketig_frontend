import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../live_monitoring/cubit/calling_monitor_cubit.dart';

class ResponseManagementScreen extends StatefulWidget {
  const ResponseManagementScreen({super.key});

  @override
  State<ResponseManagementScreen> createState() =>
      _ResponseManagementScreenState();
}

class _ResponseManagementScreenState extends State<ResponseManagementScreen> {
  LeadStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final calls = context.watch<CallingMonitorCubit>().state.calls;
    final filtered = calls.where((c) {
      return _filter == null || c.leadStatus == _filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Response Management',
          subtitle:
              'Track lead_status (interested, not_interested, callback, opt_out, no_response) via GET /calling/responses.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context
                  .read<CallingMonitorCubit>()
                  .loadResponses(leadStatus: _filter?.apiValue),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('All (${calls.length})'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final r in LeadStatus.values)
                ChoiceChip(
                  label: Text(r.apiValue),
                  selected: _filter == r,
                  onSelected: (_) => setState(() => _filter = r),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsivePaginatedCollection<CallRecordModel>(
          items: filtered,
          rowsPerPage: 6,
          columns: const [
            DataColumn(label: Text('Partner & Contact')),
            DataColumn(label: Text('IVR Lead Status')),
            DataColumn(label: Text('Triggered Channels')),
            DataColumn(label: Text('Action')),
          ],
          rowBuilder: (c) => DataRow(
            cells: [
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.organizationName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${c.contactName} • ${c.mobileNumber}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(_responseBadge(c.leadStatus, c.dtmfInput)),
              DataCell(
                Wrap(
                  spacing: 6,
                  children: [
                    if (c.smsTriggered)
                      const StatusBadge(label: 'SMS', color: AppColors.primary),
                    if (c.whatsappTriggered)
                      const StatusBadge(
                        label: 'WhatsApp',
                        color: AppColors.success,
                      ),
                    if (!c.smsTriggered && !c.whatsappTriggered)
                      const Text(
                        '-',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                  ],
                ),
              ),
              DataCell(
                OutlinedButton.icon(
                  onPressed: () => _openFollowUpDialog(context, c),
                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                  label: const Text('Update'),
                ),
              ),
            ],
          ),
          mobileCardBuilder: (c) => SaasCard(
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
                      c.organizationName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    _responseBadge(c.leadStatus, c.dtmfInput),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${c.contactName} • ${c.mobileNumber}'),
                Text(
                  c.notes,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _openFollowUpDialog(context, c),
                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                  label: const Text('Update Follow-Up'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _responseBadge(LeadStatus r, String digit) {
    final (color, label) = switch (r) {
      LeadStatus.interested => (AppColors.success, 'Press $digit • interested'),
      LeadStatus.notInterested => (
        AppColors.warning,
        'Press $digit • not_interested',
      ),
      LeadStatus.callback => (AppColors.info, 'Press $digit • callback'),
      LeadStatus.optOut => (AppColors.danger, 'Press $digit • opt_out'),
      LeadStatus.noResponse => (AppColors.textMuted, 'no_response'),
      LeadStatus.none => (AppColors.textMuted, 'none'),
    };
    return StatusBadge(label: label, color: color);
  }

  Future<void> _openFollowUpDialog(
    BuildContext context,
    CallRecordModel c,
  ) async {
    var status = c.leadStatus;
    final notesCtrl = TextEditingController(text: c.notes);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Update Lead: ${c.organizationName}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<LeadStatus>(
                  isExpanded: true,
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'lead_status'),
                  items: [
                    for (final s in LeadStatus.values)
                      DropdownMenuItem(value: s, child: Text(s.apiValue)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Coordinator Follow-Up Notes',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<CallingMonitorCubit>().updateFollowUp(
                  id: c.id,
                  leadStatus: status,
                  notes: notesCtrl.text.trim(),
                );
                Navigator.of(ctx).pop();
                showAppSnackBar(
                  context,
                  'Updated lead status for ${c.organizationName}',
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
