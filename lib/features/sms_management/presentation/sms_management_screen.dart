import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/sms_cubit.dart';

class SmsManagementScreen extends StatefulWidget {
  const SmsManagementScreen({super.key});

  @override
  State<SmsManagementScreen> createState() => _SmsManagementScreenState();
}

class _SmsManagementScreenState extends State<SmsManagementScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final smsState = context.watch<SmsCubit>().state;
    final templates = smsState.templates;
    final logs = smsState.logs;
    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'SMS Management (DLT Compliant)',
          subtitle:
              'Manage DLT templates (GET / POST /sms/templates) and delivery logs (GET /sms/logs).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<SmsCubit>().loadAll(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openTemplateDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create SMS Template'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('DLT Templates (${templates.length})'),
                selected: _tabIndex == 0,
                onSelected: (_) => setState(() => _tabIndex = 0),
              ),
              ChoiceChip(
                label: Text('Delivery Logs (${logs.length})'),
                selected: _tabIndex == 1,
                onSelected: (_) => setState(() => _tabIndex = 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_tabIndex == 0)
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 14.0;
              final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final t in templates)
                    SizedBox(
                      width: w,
                      child: SaasCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Text(
                                  t.name,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                StatusBadge(
                                  label: t.approvalStatus.apiValue
                                      .toUpperCase(),
                                  color:
                                      t.approvalStatus ==
                                          SmsTemplateApprovalStatus.approved
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Header: ${t.senderHeader} • DLT ID: ${t.dltTemplateId}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Chip(
                              label: Text('Trigger: ${t.ivrTrigger}'),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                t.content,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _openTemplateDialog(context, existing: t),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Edit'),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                  ),
                                  onPressed: () async {
                                    final ok = await showConfirmDialog(
                                      context,
                                      title: 'Delete SMS Template',
                                      message: 'Delete "${t.name}"?',
                                      confirmLabel: 'Delete',
                                      isDanger: true,
                                    );
                                    if (ok && context.mounted) {
                                      context.read<SmsCubit>().deleteTemplate(
                                        t.id,
                                      );
                                      showAppSnackBar(
                                        context,
                                        'SMS template deleted',
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 16,
                                  ),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          )
        else
          ResponsivePaginatedCollection<SmsLogModel>(
            items: logs,
            columns: const [
              DataColumn(label: Text('Recipient')),
              DataColumn(label: Text('Template & Trigger')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Sent At')),
              DataColumn(label: Text('Action')),
            ],
            rowBuilder: (l) => DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.recipientName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l.mobileNumber,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(Text('${l.templateName} (${l.triggerEvent})')),
                DataCell(_statusBadge(l.status)),
                DataCell(Text(l.sentAt)),
                DataCell(
                  l.status == SmsLogStatus.failed
                      ? OutlinedButton.icon(
                          onPressed: () {
                            context.read<SmsCubit>().retryLog(l.id);
                            showAppSnackBar(
                              context,
                              'Re-queued SMS for ${l.mobileNumber}',
                            );
                          },
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Retry'),
                        )
                      : const Text('-'),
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
                      Text(
                        l.recipientName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      _statusBadge(l.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${l.mobileNumber} • ${l.templateName}'),
                  Text(
                    '${l.triggerEvent} • ${l.sentAt}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (l.status == SmsLogStatus.failed) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<SmsCubit>().retryLog(l.id);
                        showAppSnackBar(context, 'SMS re-queued');
                      },
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Retry Delivery'),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _statusBadge(SmsLogStatus s) {
    final color = switch (s) {
      SmsLogStatus.delivered => AppColors.success,
      SmsLogStatus.sent => AppColors.info,
      SmsLogStatus.queued => AppColors.purple,
      SmsLogStatus.failed || SmsLogStatus.skippedCompliance => AppColors.danger,
    };
    return StatusBadge(label: s.apiValue.toUpperCase(), color: color);
  }

  Future<void> _openTemplateDialog(
    BuildContext context, {
    SmsTemplateModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final dltCtrl = TextEditingController(
      text: existing?.dltTemplateId ?? '1707169823410090000',
    );
    final headerCtrl = TextEditingController(
      text: existing?.senderHeader ?? 'RBSCON',
    );
    final bodyCtrl = TextEditingController(text: existing?.content ?? '');
    var trigger = existing?.ivrTrigger ?? 'Press 1 (Interested)';
    var autoSend = existing?.autoSend ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Create DLT SMS Template' : 'Edit SMS Template',
          ),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 490),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Template Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: dltCtrl,
                            decoration: const InputDecoration(
                              labelText: 'dlt_template_id *',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: headerCtrl,
                            decoration: const InputDecoration(
                              labelText: 'sender_header *',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: trigger,
                      decoration: const InputDecoration(
                        labelText: 'IVR Event Trigger',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Press 1 (Interested)',
                          child: Text('Press 1 (Interested)'),
                        ),
                        DropdownMenuItem(
                          value: 'Press 3 (Callback Required)',
                          child: Text('Press 3 (Callback Required)'),
                        ),
                        DropdownMenuItem(
                          value: 'Manual Trigger',
                          child: Text('Manual Trigger'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => trigger = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: bodyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'content *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: autoSend,
                      onChanged: (v) => setDialogState(() => autoSend = v),
                      title: const Text('Auto-Send on IVR Event'),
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
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final model = SmsTemplateModel(
                  id:
                      existing?.id ??
                      'sms_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  dltTemplateId: dltCtrl.text.trim(),
                  senderHeader: headerCtrl.text.trim(),
                  ivrTrigger: trigger,
                  content: bodyCtrl.text.trim(),
                  approvalStatus:
                      existing?.approvalStatus ??
                      SmsTemplateApprovalStatus.pendingDlt,
                  autoSend: autoSend,
                );
                if (existing == null) {
                  await context.read<SmsCubit>().createTemplate(model);
                  if (context.mounted) {
                    showAppSnackBar(context, 'SMS template created');
                  }
                } else {
                  context.read<SmsCubit>().updateTemplate(model);
                  showAppSnackBar(context, 'SMS template updated');
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
