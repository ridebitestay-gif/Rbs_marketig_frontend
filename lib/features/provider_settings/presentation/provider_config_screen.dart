import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/providers_cubit.dart';

class ProviderConfigScreen extends StatelessWidget {
  const ProviderConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final configs = context.watch<ProvidersCubit>().state.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Provider Configuration',
          subtitle:
              'Configure Telephony, SMS, WhatsApp & Storage adapters (GET / POST /providers).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<ProvidersCubit>().loadProviders(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
          ],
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
                  'Security Notice: Never enter or store live API secrets in frontend code. Use backend .env placeholders.',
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
                          '${p.channel.apiValue.toUpperCase()} • ${p.displayName}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'provider_name: ${p.providerName}',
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
                          label: 'MODE: ${p.mode.apiValue.toUpperCase()}',
                          color: p.isMockMode
                              ? AppColors.warning
                              : AppColors.success,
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
                      onPressed: () => _openEditProviderDialog(context, p),
                      icon: const Icon(Icons.tune_rounded, size: 17),
                      label: const Text('Edit Adapter Settings'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showAppSnackBar(
                          context,
                          'Mock Adapter Ping OK (${p.channel.apiValue}) — mode=${p.mode.apiValue}',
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
    ProviderConfigModel p,
  ) async {
    final callerCtrl = TextEditingController(text: p.callerIdOrHeader);
    final webhookCtrl = TextEditingController(text: p.webhookUrl);
    var mode = p.mode;
    var concurrent = p.maxConcurrentCalls;
    var cps = p.callsPerSecond;
    var daily = p.dailyLimit;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Configure ${p.channel.apiValue}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<ProviderMode>(
                    isExpanded: true,
                    initialValue: mode,
                    decoration: const InputDecoration(labelText: 'mode'),
                    items: [
                      for (final m in ProviderMode.values)
                        DropdownMenuItem(value: m, child: Text(m.apiValue)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => mode = v);
                    },
                  ),
                  const SizedBox(height: 10),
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
              onPressed: () async {
                await context.read<ProvidersCubit>().saveProvider(
                  p.copyWith(
                    mode: mode,
                    callerIdOrHeader: callerCtrl.text.trim(),
                    webhookUrl: webhookCtrl.text.trim(),
                    maxConcurrentCalls: concurrent,
                    callsPerSecond: cps,
                    dailyLimit: daily,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    'Saved ${p.channel.apiValue} adapter config',
                  );
                }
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
