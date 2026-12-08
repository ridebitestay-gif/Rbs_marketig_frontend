import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class IvrFlowBuilderScreen extends ConsumerStatefulWidget {
  const IvrFlowBuilderScreen({super.key});

  @override
  ConsumerState<IvrFlowBuilderScreen> createState() =>
      _IvrFlowBuilderScreenState();
}

class _IvrFlowBuilderScreenState extends ConsumerState<IvrFlowBuilderScreen> {
  String _selectedFlowId = 'ivr_hosp';
  String? _simResult;

  @override
  Widget build(BuildContext context) {
    final flows = ref.watch(ivrFlowsProvider);
    final flow =
        flows.where((f) => f.id == _selectedFlowId).firstOrNull ?? flows.first;
    final smsTemplates = ref.watch(smsTemplatesProvider);
    final waTemplates = ref.watch(whatsappTemplatesProvider);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'IVR & Question Builder',
          subtitle:
              'Design DTMF keypress branches (Press 1, Press 2, Press 9), automated follow-ups, and opt-out triggers.',
          actions: [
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

        // Flow selector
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

        // Visual Flow Canvas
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
                        'Timeout ${flow.timeoutSeconds}s • Max Retries ${flow.maxRetries}',
                    color: AppColors.info,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Root Node: Outbound Call Answered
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

              // Branch Nodes (DTMF Options)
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
                                color: _colorForResponse(
                                  opt.responseType,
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
                                      backgroundColor: _colorForResponse(
                                        opt.responseType,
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
                                        ref
                                            .read(ivrFlowsProvider.notifier)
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
                                  opt.actionType,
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
                                    if (opt.autoSmsTemplateId != null)
                                      const StatusBadge(
                                        label: 'Auto SMS',
                                        color: AppColors.primary,
                                      ),
                                    if (opt.autoWhatsappTemplateId != null)
                                      const StatusBadge(
                                        label: 'Auto WhatsApp',
                                        color: AppColors.success,
                                      ),
                                    if (opt.suppressContact)
                                      const StatusBadge(
                                        label: 'Do Not Call',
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

        // Interactive IVR DTMF Simulator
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
                'Test what backend actions & database states trigger when a customer presses a key.',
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
                        backgroundColor: _colorForResponse(opt.responseType),
                      ),
                      onPressed: () {
                        setState(() {
                          _simResult =
                              'Simulated DTMF "${opt.digit}" → ${opt.label} (${opt.actionType})'
                              '${opt.autoSmsTemplateId != null ? " + Queued Follow-up SMS" : ""}'
                              '${opt.suppressContact ? " + Contact Suppressed in DND Table" : ""}';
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

  Color _colorForResponse(IvrResponseType t) {
    switch (t) {
      case IvrResponseType.interested:
        return AppColors.success;
      case IvrResponseType.notInterested:
        return AppColors.warning;
      case IvrResponseType.callback:
        return AppColors.info;
      case IvrResponseType.optOut:
        return AppColors.danger;
      case IvrResponseType.noInput:
        return AppColors.textMuted;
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
        title: const Text('Create New IVR Flow'),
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
                    labelText: 'IVR Voice Script *',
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
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final id = 'ivr_${DateTime.now().millisecondsSinceEpoch}';
              ref
                  .read(ivrFlowsProvider.notifier)
                  .addFlow(
                    IvrFlowModel(
                      id: id,
                      name: nameCtrl.text.trim(),
                      categoryName: category,
                      voiceAssetId: 'voc_01',
                      voiceTitle: 'Default Marathi Prompt',
                      promptScript: scriptCtrl.text.trim(),
                      timeoutSeconds: 8,
                      maxRetries: 2,
                      options: const [
                        IvrOptionModel(
                          id: 'opt_def1',
                          digit: '1',
                          label: 'Interested',
                          actionType: 'Create Lead',
                          responseType: IvrResponseType.interested,
                          autoSmsTemplateId: null,
                          autoWhatsappTemplateId: null,
                          suppressContact: false,
                        ),
                      ],
                    ),
                  );
              setState(() => _selectedFlowId = id);
              Navigator.of(ctx).pop();
              showAppSnackBar(context, 'Created IVR Flow');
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
    final actionCtrl = TextEditingController(
      text: existing?.actionType ?? 'Save Response & Notify Coordinator',
    );
    var respType = existing?.responseType ?? IvrResponseType.callback;
    String? smsId = existing?.autoSmsTemplateId;
    String? waId = existing?.autoWhatsappTemplateId;
    var suppress = existing?.suppressContact ?? false;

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
                    TextFormField(
                      controller: actionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Backend Action',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<IvrResponseType>(
                      initialValue: respType,
                      decoration: const InputDecoration(
                        labelText: 'Response Category',
                      ),
                      items: [
                        for (final r in IvrResponseType.values)
                          DropdownMenuItem(value: r, child: Text(r.name)),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() {
                            respType = v;
                            if (v == IvrResponseType.optOut) suppress = true;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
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
                      title: const Text('Add Contact to DND Suppression List'),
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
                  actionType: actionCtrl.text.trim(),
                  responseType: respType,
                  autoSmsTemplateId: smsId,
                  autoWhatsappTemplateId: waId,
                  suppressContact: suppress,
                );
                if (existing == null) {
                  ref.read(ivrFlowsProvider.notifier).addOption(flow.id, model);
                  showAppSnackBar(
                    context,
                    'Added Press ${model.digit} to IVR Flow',
                  );
                } else {
                  ref
                      .read(ivrFlowsProvider.notifier)
                      .updateOption(flow.id, model);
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
