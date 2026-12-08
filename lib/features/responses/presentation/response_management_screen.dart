import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';

class ResponseManagementScreen extends ConsumerStatefulWidget {
  const ResponseManagementScreen({super.key});

  @override
  ConsumerState<ResponseManagementScreen> createState() =>
      _ResponseManagementScreenState();
}

class _ResponseManagementScreenState
    extends ConsumerState<ResponseManagementScreen> {
  IvrResponseType? _filter;

  @override
  Widget build(BuildContext context) {
    final calls = ref.watch(callsProvider);
    final filtered = calls.where((c) {
      return _filter == null || c.responseType == _filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Response Management',
          subtitle:
              'Track Interested leads (Press 1), Not Interested (Press 2), Callback requests, and Opt-outs (Press 9).',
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
              for (final r in IvrResponseType.values)
                ChoiceChip(
                  label: Text(r.name),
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
            DataColumn(label: Text('IVR Response')),
            DataColumn(label: Text('Follow-Up Status')),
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
                      c.businessName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${c.contactName} • ${c.mobile}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(_responseBadge(c.responseType, c.dtmfInput)),
              DataCell(Text(c.followUpStatus)),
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
                      c.businessName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    _responseBadge(c.responseType, c.dtmfInput),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${c.contactName} • ${c.mobile}'),
                Text(
                  'Follow-up: ${c.followUpStatus} • ${c.notes}',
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

  Widget _responseBadge(IvrResponseType r, String digit) {
    final (color, label) = switch (r) {
      IvrResponseType.interested => (
        AppColors.success,
        'Press $digit • Interested',
      ),
      IvrResponseType.notInterested => (
        AppColors.warning,
        'Press $digit • Not Interested',
      ),
      IvrResponseType.callback => (AppColors.info, 'Press $digit • Callback'),
      IvrResponseType.optOut => (AppColors.danger, 'Press $digit • Opt-out'),
      IvrResponseType.noInput => (AppColors.textMuted, 'No Input'),
    };
    return StatusBadge(label: label, color: color);
  }

  Future<void> _openFollowUpDialog(
    BuildContext context,
    CallRecordModel c,
  ) async {
    var status = c.followUpStatus;
    final notesCtrl = TextEditingController(text: c.notes);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Update Lead: ${c.businessName}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue:
                      [
                        'Callback Scheduled',
                        'Callback Required',
                        'Onboarded',
                        'Closed',
                        'Suppressed',
                        'Pending',
                        'Live',
                        'In BullMQ Queue',
                        'Retry Exhausted',
                      ].contains(status)
                      ? status
                      : 'Callback Required',
                  decoration: const InputDecoration(
                    labelText: 'Follow-Up Status',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Callback Scheduled',
                      child: Text('Callback Scheduled'),
                    ),
                    DropdownMenuItem(
                      value: 'Callback Required',
                      child: Text('Callback Required'),
                    ),
                    DropdownMenuItem(
                      value: 'Onboarded',
                      child: Text('Onboarded'),
                    ),
                    DropdownMenuItem(value: 'Closed', child: Text('Closed')),
                    DropdownMenuItem(
                      value: 'Suppressed',
                      child: Text('Suppressed'),
                    ),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Live', child: Text('Live')),
                    DropdownMenuItem(
                      value: 'In BullMQ Queue',
                      child: Text('In BullMQ Queue'),
                    ),
                    DropdownMenuItem(
                      value: 'Retry Exhausted',
                      child: Text('Retry Exhausted'),
                    ),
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
                ref
                    .read(callsProvider.notifier)
                    .updateFollowUp(
                      id: c.id,
                      followUpStatus: status,
                      notes: notesCtrl.text.trim(),
                    );
                Navigator.of(ctx).pop();
                showAppSnackBar(
                  context,
                  'Updated follow-up for ${c.businessName}',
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
