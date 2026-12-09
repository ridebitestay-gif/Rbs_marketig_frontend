import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../sms_management/cubit/sms_cubit.dart';
import '../../whatsapp_management/cubit/whatsapp_cubit.dart';
import '../cubit/ivr_builder_cubit.dart';

class IvrFlowBuilderScreen extends StatefulWidget {
  const IvrFlowBuilderScreen({super.key});

  @override
  State<IvrFlowBuilderScreen> createState() => _IvrFlowBuilderScreenState();
}

class _IvrFlowBuilderScreenState extends State<IvrFlowBuilderScreen> {
  String _selectedFlowId = '1';
  String? _simResult;

  @override
  Widget build(BuildContext context) {
    final flows = context.watch<IvrBuilderCubit>().state.flows;
    final flow =
        flows.where((f) => f.id == _selectedFlowId).firstOrNull ?? flows.first;
    final smsTemplates = context.watch<SmsCubit>().state.templates;
    final waTemplates = context.watch<WhatsappCubit>().state.templates;
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'IVR & Question Builder',
          subtitle:
              'Design DTMF keypress branches (GET / POST /ivr-flows) using backend action_type enums.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<IvrBuilderCubit>().loadFlows(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
            OutlinedButton.icon(
              onPressed: () => _openAddOptionDialog(
                context,
                flow,
                smsTemplates,
                waTemplates,
              ),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Add DTMF Option'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openCreateFlowDialog(context),
              icon: const Icon(Icons.account_tree_outlined, size: 18),
              label: const Text('New IVR Flow'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Active Flow:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final f in flows)
                ChoiceChip(
                  label: Text('${f.name} (${f.categoryName})'),
                  selected: f.id == flow.id,
                  onSelected: (_) => setState(() {
                    _selectedFlowId = f.id;
                    _simResult = null;
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 10,
                runSpacing: 8,
                children: [
                  const Text(
                    'Visual IVR Flow Canvas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  StatusBadge(
                    label:
                        'Timeout ${flow.timeoutSeconds}s • Max Digits ${flow.maxDigits}',
                    color: AppColors.info,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 560),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.sidebarBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone_in_talk_rounded,
                            color: Color(0xFF60A5FA),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Customer Answers Call → Play Voice Prompt',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        flow.promptScript,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.sidebarText,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Icon(
                  Icons.arrow_downward_rounded,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isMobile
                      ? 1
                      : constraints.maxWidth >= 900
                      ? 3
                      : 2;
                  const spacing = 14.0;
                  final w =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final opt in flow.options)
                        SizedBox(
                          width: w,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _colorForAction(
                                  opt.actionType,
                                ).withValues(alpha: 0.45),
                                width: 1.3,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: _colorForAction(
                                        opt.actionType,
                                      ),
                                      child: Text(
                                        opt.digit,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Press ${opt.digit}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit DTMF Option',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                      onPressed: () => _openAddOptionDialog(
                                        context,
                                        flow,
                                        smsTemplates,
                                        waTemplates,
                                        existing: opt,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete Option',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: AppColors.danger,
                                      ),
                                      onPressed: () {
                                        context
                                            .read<IvrBuilderCubit>()
                                            .deleteOption(flow.id, opt.id);
                                        showAppSnackBar(
                                          context,
                                          'Removed Press ${opt.digit}',
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  opt.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'action_type: ${opt.actionType.apiValue}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (opt.triggerSmsTemplateId != null)
                                      const StatusBadge(
                                        label: 'Auto SMS',
                                        color: AppColors.primary,
                                      ),
                                    if (opt.triggerWhatsappTemplateId != null)
                                      const StatusBadge(
                                        label: 'Auto WhatsApp',
                                        color: AppColors.success,
                                      ),
                                    if (opt.suppressOnSelect)
                                      const StatusBadge(
                                        label: 'suppress_on_select',
                                        color: AppColors.danger,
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Interactive IVR Keypad Simulator (Mock Test)',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Simulate DTMF response mapping before running campaign.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final opt in flow.options)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _colorForAction(opt.actionType),
                      ),
                      onPressed: () {
                        setState(() {
                          _simResult =
                              'Simulated DTMF "${opt.digit}" → ${opt.label} (${opt.actionType.apiValue})'
                              '${opt.triggerSmsTemplateId != null ? " + Trigger SMS #${opt.triggerSmsTemplateId}" : ""}'
                              '${opt.suppressOnSelect ? " + Added to Suppression List" : ""}';
                        });
                      },
                      child: Text('Simulate Press ${opt.digit}'),
                    ),
                ],
              ),
              if (_simResult != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _simResult!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Color _colorForAction(IvrActionType t) {
    switch (t) {
      case IvrActionType.interested:
        return AppColors.success;
      case IvrActionType.notInterested:
        return AppColors.warning;
      case IvrActionType.callback:
      case IvrActionType.transfer:
        return AppColors.info;
      case IvrActionType.optOut:
        return AppColors.danger;
      case IvrActionType.custom:
        return AppColors.purple;
    }
  }

  Future<void> _openCreateFlowDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final scriptCtrl = TextEditingController();
    var category = 'Restaurants';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New IVR Flow (POST /ivr-flows)'),
        content: SizedBox(
          width: Responsive.dialogWidth(ctx, maxWidth: 480),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Flow Name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Hospitals',
                      child: Text('Hospitals'),
                    ),
                    DropdownMenuItem(value: 'Hotels', child: Text('Hotels')),
                    DropdownMenuItem(
                      value: 'Restaurants',
                      child: Text('Restaurants'),
                    ),
                    DropdownMenuItem(value: 'Drivers', child: Text('Drivers')),
                  ],
                  onChanged: (v) {
                    if (v != null) category = v;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: scriptCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'IVR Voice Description / Script *',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ],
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
              final id = 'ivr_${DateTime.now().millisecondsSinceEpoch}';
              final created = await context.read<IvrBuilderCubit>().createFlow(
                IvrFlowModel(
                  id: id,
                  name: nameCtrl.text.trim(),
                  description: scriptCtrl.text.trim(),
                  categoryName: category,
                  voiceAssetId: '1',
                  voiceTitle: 'Default Marathi Prompt',
                  promptScript: scriptCtrl.text.trim(),
                  maxDigits: 1,
                  timeoutSeconds: 10,
                  maxRetries: 2,
                  options: const [
                    IvrOptionModel(
                      id: 'opt_def1',
                      digit: '1',
                      label: 'Interested',
                      actionType: IvrActionType.interested,
                      triggerSmsTemplateId: '1',
                      triggerWhatsappTemplateId: null,
                      suppressOnSelect: false,
                    ),
                  ],
                ),
              );
              setState(() => _selectedFlowId = created.id);
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) showAppSnackBar(context, 'Created IVR Flow');
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddOptionDialog(
    BuildContext context,
    IvrFlowModel flow,
    List<SmsTemplateModel> smsList,
    List<WhatsappTemplateModel> waList, {
    IvrOptionModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final digitCtrl = TextEditingController(text: existing?.digit ?? '3');
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    var actionType = existing?.actionType ?? IvrActionType.callback;
    String? smsId = existing?.triggerSmsTemplateId;
    String? waId = existing?.triggerWhatsappTemplateId;
    var suppress = existing?.suppressOnSelect ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add DTMF Option' : 'Edit DTMF Option',
          ),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 480),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: digitCtrl,
                      maxLength: 1,
                      decoration: const InputDecoration(
                        labelText: 'DTMF Digit (0-9) *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Option Label *',
                        hintText: 'e.g., Callback Required',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<IvrActionType>(
                      isExpanded: true,
                      initialValue: actionType,
                      decoration: const InputDecoration(
                        labelText: 'action_type Enum',
                      ),
                      items: [
                        for (final r in IvrActionType.values)
                          DropdownMenuItem(value: r, child: Text(r.apiValue)),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() {
                            actionType = v;
                            if (v == IvrActionType.optOut) suppress = true;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: smsId,
                      decoration: const InputDecoration(
                        labelText: 'Trigger Auto SMS Template',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('None'),
                        ),
                        for (final s in smsList)
                          DropdownMenuItem(value: s.id, child: Text(s.name)),
                      ],
                      onChanged: (v) => setDialogState(() => smsId = v),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: waId,
                      decoration: const InputDecoration(
                        labelText: 'Trigger Auto WhatsApp Template',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('None'),
                        ),
                        for (final w in waList)
                          DropdownMenuItem(value: w.id, child: Text(w.name)),
                      ],
                      onChanged: (v) => setDialogState(() => waId = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: suppress,
                      onChanged: (v) => setDialogState(() => suppress = v),
                      title: const Text('suppress_on_select (DND Suppression)'),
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
                final model = IvrOptionModel(
                  id:
                      existing?.id ??
                      'opt_${DateTime.now().millisecondsSinceEpoch}',
                  digit: digitCtrl.text.trim(),
                  label: labelCtrl.text.trim(),
                  actionType: actionType,
                  triggerSmsTemplateId: smsId,
                  triggerWhatsappTemplateId: waId,
                  suppressOnSelect: suppress,
                );
                if (existing == null) {
                  context.read<IvrBuilderCubit>().addOption(flow.id, model);
                  showAppSnackBar(
                    context,
                    'Added Press ${model.digit} to IVR Flow',
                  );
                } else {
                  context.read<IvrBuilderCubit>().updateOption(flow.id, model);
                  showAppSnackBar(context, 'Updated Press ${model.digit}');
                }
                Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Add Option' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
