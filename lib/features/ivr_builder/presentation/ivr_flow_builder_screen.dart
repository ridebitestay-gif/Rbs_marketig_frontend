import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../sms_management/cubit/sms_cubit.dart';
import '../../voice_library/cubit/voice_library_cubit.dart';
import '../cubit/ivr_builder_cubit.dart';

class IvrFlowBuilderScreen extends StatefulWidget {
  const IvrFlowBuilderScreen({super.key});

  @override
  State<IvrFlowBuilderScreen> createState() => _IvrFlowBuilderScreenState();
}

class _IvrFlowBuilderScreenState extends State<IvrFlowBuilderScreen> {
  String? _selectedFlowId;
  String? _simResult;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<IvrBuilderCubit>().loadFlows();
      context.read<VoiceLibraryCubit>().loadVoiceAssets();
      context.read<SmsCubit>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ivrState = context.watch<IvrBuilderCubit>().state;
    final flows = ivrState.flows;
    final voices = context.watch<VoiceLibraryCubit>().state.items;
    final smsTemplates = context.watch<SmsCubit>().state.templates;
    final isMobile = Responsive.isMobile(context);

    final activeFlow = flows.isEmpty
        ? null
        : (flows.where((f) => f.id == _selectedFlowId).firstOrNull ??
              flows.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'IVR & Question Builder',
          subtitle:
              'Design DTMF keypress branches (GET / POST /ivr-flows) with backend action_type enums.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<IvrBuilderCubit>().loadFlows(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () =>
                  _openCreateFlowDialog(context, voices, smsTemplates),
              icon: const Icon(Icons.account_tree_outlined, size: 18),
              label: const Text('New IVR Flow'),
            ),
          ],
        ),
        if (ivrState.isLoading)
          const LoadingStateWidget(message: 'Loading IVR flows...')
        else if (ivrState.errorMessage != null && flows.isEmpty)
          ErrorStateWidget(
            message: ivrState.errorMessage!,
            onRetry: () => context.read<IvrBuilderCubit>().loadFlows(),
          )
        else if (activeFlow == null)
          EmptyStateWidget(
            icon: Icons.account_tree_outlined,
            title: 'No IVR flows created',
            message:
                'Create an IVR flow mapping DTMF keys (1, 2, 9) to actions.',
            actionLabel: 'New IVR Flow',
            onAction: () =>
                _openCreateFlowDialog(context, voices, smsTemplates),
          )
        else ...[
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
                    label: Text(f.name),
                    selected: f.id == activeFlow.id,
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusBadge(
                      label:
                          'Timeout ${activeFlow.timeoutSeconds}s • Max Digits ${activeFlow.maxDigits}',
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
                          '${activeFlow.voiceTitle} — ${activeFlow.description}',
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
                        for (final opt in activeFlow.options)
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
                                          'Press ${opt.digit} • ${opt.label}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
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
                                        StatusBadge(
                                          label:
                                              'SMS #${opt.triggerSmsTemplateId}',
                                          color: AppColors.primary,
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
                  'Interactive IVR Keypad Preview',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final opt in activeFlow.options)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _colorForAction(opt.actionType),
                        ),
                        onPressed: () {
                          setState(() {
                            _simResult =
                                'DTMF "${opt.digit}" → ${opt.label} (${opt.actionType.apiValue})'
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

  Future<void> _openCreateFlowDialog(
    BuildContext context,
    List<VoiceAssetModel> voices,
    List<SmsTemplateModel> smsTemplates,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var voiceId = voices.isNotEmpty ? voices.first.id : '1';
    String? smsId = smsTemplates.isNotEmpty ? smsTemplates.first.id : null;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create New IVR Flow (POST /ivr-flows)'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 480),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Flow Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description / Script *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    if (voices.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: voiceId,
                        decoration: const InputDecoration(
                          labelText: 'voice_asset_id',
                        ),
                        items: [
                          for (final v in voices)
                            DropdownMenuItem(value: v.id, child: Text(v.title)),
                        ],
                        onChanged: (v) {
                          if (v != null) setDialogState(() => voiceId = v);
                        },
                      ),
                    ],
                    if (smsTemplates.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: smsId,
                        decoration: const InputDecoration(
                          labelText: 'Press 1 Follow-up SMS Template',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('None'),
                          ),
                          for (final s in smsTemplates)
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                        ],
                        onChanged: (v) => setDialogState(() => smsId = v),
                      ),
                    ],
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
                final (created, err) = await context
                    .read<IvrBuilderCubit>()
                    .createFlow(
                      IvrFlowModel(
                        id: '',
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        voiceAssetId: voiceId,
                        voiceTitle: '',
                        maxDigits: 1,
                        timeoutSeconds: 10,
                        options: [
                          IvrOptionModel(
                            id: '1',
                            digit: '1',
                            label: 'Interested',
                            actionType: IvrActionType.interested,
                            triggerSmsTemplateId: smsId,
                            suppressOnSelect: false,
                          ),
                          const IvrOptionModel(
                            id: '2',
                            digit: '2',
                            label: 'Not Interested',
                            actionType: IvrActionType.notInterested,
                            triggerSmsTemplateId: null,
                            suppressOnSelect: false,
                          ),
                          const IvrOptionModel(
                            id: '3',
                            digit: '9',
                            label: 'Opt-out',
                            actionType: IvrActionType.optOut,
                            triggerSmsTemplateId: null,
                            suppressOnSelect: true,
                          ),
                        ],
                      ),
                    );
                if (created != null) {
                  setState(() => _selectedFlowId = created.id);
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    err ?? 'Created IVR Flow',
                    isError: err != null,
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
