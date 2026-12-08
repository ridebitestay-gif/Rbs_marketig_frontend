import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';

class WhatsappManagementScreen extends ConsumerStatefulWidget {
  const WhatsappManagementScreen({super.key});

  @override
  ConsumerState<WhatsappManagementScreen> createState() =>
      _WhatsappManagementScreenState();
}

class _WhatsappManagementScreenState
    extends ConsumerState<WhatsappManagementScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(whatsappTemplatesProvider);
    final logs = ref.watch(whatsappLogsProvider);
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
          title: 'WhatsApp Management (Official BSP)',
          subtitle:
              'Manage BSP-approved WhatsApp templates (Gupshup / Interakt / AiSensy) and opt-in delivery logs.',
          actions: [
            ElevatedButton.icon(
              onPressed: () => _openTemplateDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add WhatsApp Template'),
            ),
          ],
        ),
        SaasCard(
          color: AppColors.successLight,
          borderColor: AppColors.success.withValues(alpha: 0.3),
          child: const Row(
            children: [
              Icon(Icons.verified_outlined, color: AppColors.success),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Official BSP Policy: Only Meta-approved templates and explicitly opted-in WhatsApp contacts are eligible. Unofficial WhatsApp Web automation is disabled.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SaasCard(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('BSP Templates (${templates.length})'),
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
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                StatusBadge(
                                  label: t.approvalStatus,
                                  color: t.approvalStatus == 'APPROVED'
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${t.bspName} • ${t.category} • ${t.language}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.success.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              child: Text(
                                t.body,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            const SizedBox(height: 10),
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
                                      title: 'Delete WhatsApp Template',
                                      message: 'Delete "${t.name}"?',
                                      confirmLabel: 'Delete',
                                      isDanger: true,
                                    );
                                    if (ok && context.mounted) {
                                      ref
                                          .read(
                                            whatsappTemplatesProvider.notifier,
                                          )
                                          .deleteTemplate(t.id);
                                      showAppSnackBar(
                                        context,
                                        'WhatsApp template deleted',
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
          ResponsivePaginatedCollection<WhatsappLogModel>(
            items: logs,
            columns: const [
              DataColumn(label: Text('Recipient')),
              DataColumn(label: Text('Template')),
              DataColumn(label: Text('BSP')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Sent At')),
            ],
            rowBuilder: (l) => DataRow(
              cells: [
                DataCell(Text('${l.recipientName} (${l.mobile})')),
                DataCell(Text(l.templateName)),
                DataCell(Text(l.bspName)),
                DataCell(
                  StatusBadge(
                    label: l.status.name.toUpperCase(),
                    color: l.status == DeliveryStatus.delivered
                        ? AppColors.success
                        : AppColors.info,
                  ),
                ),
                DataCell(Text(l.sentAt)),
              ],
            ),
            mobileCardBuilder: (l) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l.recipientName} (${l.mobile})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('${l.templateName} • ${l.bspName}'),
                  const SizedBox(height: 6),
                  StatusBadge(
                    label: l.status.name.toUpperCase(),
                    color: AppColors.success,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openTemplateDialog(
    BuildContext context, {
    WhatsappTemplateModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    var bsp = existing?.bspName ?? 'Gupshup (Mock BSP)';
    var category = existing?.category ?? 'UTILITY';
    var lang = existing?.language ?? 'Marathi (mr)';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'New WhatsApp Template'
                : 'Edit WhatsApp Template',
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
                        labelText: 'Template Slug Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: bsp,
                      decoration: const InputDecoration(
                        labelText: 'BSP Provider',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Gupshup (Mock BSP)',
                          child: Text('Gupshup (Mock BSP)'),
                        ),
                        DropdownMenuItem(
                          value: 'Interakt (Mock BSP)',
                          child: Text('Interakt (Mock BSP)'),
                        ),
                        DropdownMenuItem(
                          value: 'AiSensy (Mock BSP)',
                          child: Text('AiSensy (Mock BSP)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => bsp = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'UTILITY',
                                child: Text('UTILITY'),
                              ),
                              DropdownMenuItem(
                                value: 'MARKETING',
                                child: Text('MARKETING'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setDialogState(() => category = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: lang,
                            decoration: const InputDecoration(
                              labelText: 'Language',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Marathi (mr)',
                                child: Text('Marathi (mr)'),
                              ),
                              DropdownMenuItem(
                                value: 'English (en)',
                                child: Text('English (en)'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setDialogState(() => lang = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: bodyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Template Body *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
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
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final model = WhatsappTemplateModel(
                  id:
                      existing?.id ??
                      'wa_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  bspName: bsp,
                  category: category,
                  language: lang,
                  approvalStatus: existing?.approvalStatus ?? 'PENDING_BSP',
                  ivrTrigger: 'Press 1 (Interested)',
                  body: bodyCtrl.text.trim(),
                  optInRequired: true,
                );
                if (existing == null) {
                  ref
                      .read(whatsappTemplatesProvider.notifier)
                      .addTemplate(model);
                  showAppSnackBar(context, 'WhatsApp template added');
                } else {
                  ref
                      .read(whatsappTemplatesProvider.notifier)
                      .updateTemplate(model);
                  showAppSnackBar(context, 'WhatsApp template updated');
                }
                Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Save Template' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}
