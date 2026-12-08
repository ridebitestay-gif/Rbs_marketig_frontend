import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class ProviderConfigScreen extends ConsumerWidget {
  const ProviderConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configs = ref.watch(providerConfigsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Provider Configuration',
          subtitle:
              'Configure Cloud Telephony, DLT SMS, and Official WhatsApp BSP adapters. All credentials remain backend env placeholders.',
        ),
        SaasCard(
          color: AppColors.warningLight,
          borderColor: AppColors.warning.withValues(alpha: 0.35),
          child: const Row(
            children: [
              Icon(Icons.key_off_outlined, color: AppColors.warning),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Security Notice: Never enter or store live API secrets in frontend code. Use backend .env placeholders (TELEPHONY_API_KEY=, SMS_API_KEY=, WHATSAPP_API_KEY=).',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final p in configs) ...[
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.channel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          p.providerName,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        StatusBadge(
                          label: p.isMockMode ? 'MOCK ADAPTER' : 'LIVE READY',
                          color: AppColors.warning,
                        ),
                        StatusBadge(
                          label: p.isConfigured ? 'CONFIGURED' : 'KEYS PENDING',
                          color: p.isConfigured
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _FieldKv('Caller ID / Sender', p.callerIdOrHeader),
                    _FieldKv('API Key Env Var', p.apiKeyPlaceholder),
                    _FieldKv('Secret / Entity Var', p.apiSecretPlaceholder),
                    _FieldKv('Webhook Endpoint', p.webhookUrl),
                    _FieldKv('Max Concurrent', '${p.maxConcurrentCalls}'),
                    _FieldKv('Rate Limit (CPS)', '${p.callsPerSecond}/sec'),
                    _FieldKv('Daily Cap', '${p.dailyLimit}'),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _openEditProviderDialog(context, ref, p),
                      icon: const Icon(Icons.tune_rounded, size: 17),
                      label: const Text('Edit Adapter Settings'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showAppSnackBar(
                          context,
                          'Mock Adapter Ping OK (${p.channel}) — No live network request sent.',
                        );
                      },
                      icon: const Icon(Icons.network_check_rounded, size: 17),
                      label: const Text('Test Mock Adapter'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Future<void> _openEditProviderDialog(
    BuildContext context,
    WidgetRef ref,
    ProviderConfigModel p,
  ) async {
    final callerCtrl = TextEditingController(text: p.callerIdOrHeader);
    final webhookCtrl = TextEditingController(text: p.webhookUrl);
    var concurrent = p.maxConcurrentCalls;
    var cps = p.callsPerSecond;
    var daily = p.dailyLimit;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Configure ${p.channel}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: callerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Caller ID / Sender Header Placeholder',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: webhookCtrl,
                    decoration: const InputDecoration(labelText: 'Webhook URL'),
                  ),
                  const SizedBox(height: 14),
                  Text('Max Concurrent: $concurrent'),
                  Slider(
                    value: concurrent.toDouble(),
                    min: 1,
                    max: 25,
                    divisions: 24,
                    onChanged: (v) =>
                        setDialogState(() => concurrent = v.round()),
                  ),
                  Text('Calls / Messages per Second (CPS): $cps'),
                  Slider(
                    value: cps.toDouble(),
                    min: 1,
                    max: 15,
                    divisions: 14,
                    onChanged: (v) => setDialogState(() => cps = v.round()),
                  ),
                  Text('Daily Limit: $daily'),
                  Slider(
                    value: daily.toDouble(),
                    min: 100,
                    max: 10000,
                    divisions: 99,
                    onChanged: (v) => setDialogState(() => daily = v.round()),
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
                ref
                    .read(providerConfigsProvider.notifier)
                    .updateConfig(
                      p.copyWith(
                        callerIdOrHeader: callerCtrl.text.trim(),
                        webhookUrl: webhookCtrl.text.trim(),
                        maxConcurrentCalls: concurrent,
                        callsPerSecond: cps,
                        dailyLimit: daily,
                      ),
                    );
                Navigator.of(ctx).pop();
                showAppSnackBar(
                  context,
                  'Updated ${p.channel} placeholder config',
                );
              },
              child: const Text('Save Config'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldKv extends StatelessWidget {
  const _FieldKv(this.k, this.v);

  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            k,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            v,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
