import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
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
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<SmsCubit>().loadAll();
    });
  }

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
              label: const Text('Refresh'),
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
        if (smsState.isLoading)
          const LoadingStateWidget(message: 'Loading SMS data...')
        else if (smsState.errorMessage != null &&
            templates.isEmpty &&
            logs.isEmpty)
          ErrorStateWidget(
            message: smsState.errorMessage!,
            onRetry: () => context.read<SmsCubit>().loadAll(),
          )
        else if (_tabIndex == 0)
          templates.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.sms_outlined,
                  title: 'No SMS templates found',
                  message: 'Create a DLT-compatible SMS template.',
                  actionLabel: 'Create SMS Template',
                  onAction: () => _openTemplateDialog(context),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 14.0;
                    final w =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;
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
                                                SmsTemplateApprovalStatus
                                                    .approved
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
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      t.content,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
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
              DataColumn(label: Text('Mobile Number')),
              DataColumn(label: Text('Template')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Provider Ref')),
              DataColumn(label: Text('Sent At')),
            ],
            rowBuilder: (l) => DataRow(
              cells: [
                DataCell(Text(l.mobileNumber)),
                DataCell(Text(l.templateName)),
                DataCell(_statusBadge(l.status)),
                DataCell(Text(l.providerRef)),
                DataCell(Text(l.sentAt)),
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
                        l.mobileNumber,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      _statusBadge(l.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${l.templateName} • ${l.providerRef}'),
                  Text(
                    l.sentAt,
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

  Widget _statusBadge(SmsLogStatus s) {
    final color = switch (s) {
      SmsLogStatus.delivered => AppColors.success,
      SmsLogStatus.sent => AppColors.info,
      SmsLogStatus.queued => AppColors.purple,
      SmsLogStatus.failed || SmsLogStatus.skippedCompliance => AppColors.danger,
    };
    return StatusBadge(label: s.apiValue.toUpperCase(), color: color);
  }

  Future<void> _openTemplateDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final dltCtrl = TextEditingController();
    final headerCtrl = TextEditingController(text: 'RBSCON');
    final bodyCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create DLT SMS Template (POST /sms/templates)'),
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
                            labelText: 'dlt_template_id',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: headerCtrl,
                          decoration: const InputDecoration(
                            labelText: 'sender_header',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: bodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'content *'),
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
              final err = await context.read<SmsCubit>().createTemplate(
                name: nameCtrl.text.trim(),
                dltTemplateId: dltCtrl.text.trim(),
                senderHeader: headerCtrl.text.trim(),
                content: bodyCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  err ?? 'SMS template created',
                  isError: err != null,
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
