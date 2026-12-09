import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/whatsapp_cubit.dart';

class WhatsappManagementScreen extends StatefulWidget {
  const WhatsappManagementScreen({super.key});

  @override
  State<WhatsappManagementScreen> createState() =>
      _WhatsappManagementScreenState();
}

class _WhatsappManagementScreenState extends State<WhatsappManagementScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final waState = context.watch<WhatsappCubit>().state;
    final templates = waState.templates;
    final logs = waState.logs;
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
              'Manage BSP-approved WhatsApp templates (GET / POST /whatsapp/templates) and delivery logs.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<WhatsappCubit>().loadAll(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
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
                  'Official BSP Policy: Only Meta-approved templates and explicitly opted-in WhatsApp contacts are eligible.',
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
                                  label: t.approvalStatus.apiValue
                                      .toUpperCase(),
                                  color:
                                      t.approvalStatus ==
                                          WhatsappTemplateApprovalStatus
                                              .approved
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${t.bspName} • ${t.category} • lang: ${t.language}',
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
                                t.bodyText,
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
                                      context
                                          .read<WhatsappCubit>()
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
                DataCell(Text('${l.recipientName} (${l.mobileNumber})')),
                DataCell(Text(l.templateName)),
                DataCell(Text(l.bspName)),
                DataCell(
                  StatusBadge(
                    label: l.status.apiValue.toUpperCase(),
                    color:
                        l.status == WhatsappLogStatus.delivered ||
                            l.status == WhatsappLogStatus.read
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
                    '${l.recipientName} (${l.mobileNumber})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('${l.templateName} • ${l.bspName}'),
                  const SizedBox(height: 6),
                  StatusBadge(
                    label: l.status.apiValue.toUpperCase(),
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
    final bspIdCtrl = TextEditingController(
      text: existing?.bspTemplateId ?? 'BSP_WA_NEW',
    );
    final bodyCtrl = TextEditingController(text: existing?.bodyText ?? '');
    var bsp = existing?.bspName ?? 'Gupshup (Mock BSP)';
    var category = existing?.category ?? 'UTILITY';
    var lang = existing?.language ?? 'mr';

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
                    TextFormField(
                      controller: bspIdCtrl,
                      decoration: const InputDecoration(
                        labelText: 'bsp_template_id',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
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
                            isExpanded: true,
                            initialValue: category,
                            decoration: const InputDecoration(
                              labelText: 'category',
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
                            isExpanded: true,
                            initialValue: lang,
                            decoration: const InputDecoration(
                              labelText: 'language',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'mr',
                                child: Text('mr (Marathi)'),
                              ),
                              DropdownMenuItem(
                                value: 'en',
                                child: Text('en (English)'),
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
                        labelText: 'body_text *',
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
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final model = WhatsappTemplateModel(
                  id:
                      existing?.id ??
                      'wa_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  bspTemplateId: bspIdCtrl.text.trim(),
                  bspName: bsp,
                  category: category,
                  language: lang,
                  approvalStatus:
                      existing?.approvalStatus ??
                      WhatsappTemplateApprovalStatus.pendingMeta,
                  ivrTrigger: 'Press 1 (Interested)',
                  bodyText: bodyCtrl.text.trim(),
                  optInRequired: true,
                );
                if (existing == null) {
                  await context.read<WhatsappCubit>().createTemplate(model);
                  if (context.mounted) {
                    showAppSnackBar(context, 'WhatsApp template added');
                  }
                } else {
                  context.read<WhatsappCubit>().updateTemplate(model);
                  showAppSnackBar(context, 'WhatsApp template updated');
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Save Template' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}
