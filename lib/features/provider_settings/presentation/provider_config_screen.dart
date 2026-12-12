import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/providers_cubit.dart';

class ProviderConfigScreen extends StatefulWidget {
  const ProviderConfigScreen({super.key});

  @override
  State<ProviderConfigScreen> createState() => _ProviderConfigScreenState();
}

class _ProviderConfigScreenState extends State<ProviderConfigScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ProvidersCubit>().loadProviders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProvidersCubit>().state;
    final configs = state.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Provider Configuration',
          subtitle:
              'Manage Telephony, SMS, WhatsApp & Storage adapters (GET / POST /providers).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<ProvidersCubit>().loadProviders(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openProviderDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Provider'),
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
                  'Security Notice: Store live API secrets only in backend environment variables or secret managers — never embed secrets in frontend code.',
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
        if (state.isLoading && configs.isEmpty)
          const LoadingStateWidget(
            message: 'Loading provider configurations...',
          )
        else if (state.errorMessage != null && configs.isEmpty)
          ErrorStateWidget(
            message: state.errorMessage!,
            onRetry: () => context.read<ProvidersCubit>().loadProviders(),
          )
        else if (configs.isEmpty)
          EmptyStateWidget(
            icon: Icons.hub_outlined,
            title: 'No providers configured yet',
            message:
                'Register a Telephony, SMS, WhatsApp BSP, or Storage adapter using POST /providers.',
            actionLabel: 'Add Provider',
            onAction: () => _openProviderDialog(context),
          )
        else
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
                            'provider_name: ${p.providerName} • ID #${p.id}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusBadge(
                            label: 'MODE: ${p.mode.apiValue.toUpperCase()}',
                            color: p.isMockMode
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                          StatusBadge(
                            label: p.isActive ? 'ACTIVE' : 'INACTIVE',
                            color: p.isActive
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (p.configJson.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          for (final entry in p.configJson.entries)
                            Text(
                              '${entry.key}: ${entry.value}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openProviderDialog(context, existing: p),
                        icon: const Icon(Icons.tune_rounded, size: 17),
                        label: const Text('Update Configuration'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final nextMode = p.isMockMode
                              ? ProviderMode.live
                              : ProviderMode.mock;
                          final err = await context
                              .read<ProvidersCubit>()
                              .saveProvider(
                                channel: p.channel,
                                providerName: p.providerName,
                                displayName: p.displayName,
                                mode: nextMode,
                                configJson: p.configJson,
                              );
                          if (!context.mounted) return;
                          if (err != null) {
                            showAppSnackBar(context, err, isError: true);
                          } else {
                            showAppSnackBar(
                              context,
                              'Saved ${p.displayName} with mode=${nextMode.apiValue}',
                            );
                          }
                        },
                        icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                        label: Text(
                          p.isMockMode ? 'Switch to Live' : 'Switch to Mock',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Future<void> _openProviderDialog(
    BuildContext context, {
    ProviderConfigModel? existing,
  }) async {
    final cubit = context.read<ProvidersCubit>();
    var channel = existing?.channel ?? ProviderChannel.telephony;
    var mode = existing?.mode ?? ProviderMode.mock;
    final providerNameCtrl = TextEditingController(
      text: existing?.providerName ?? '',
    );
    final displayNameCtrl = TextEditingController(
      text: existing?.displayName ?? '',
    );
    final configCtrl = TextEditingController(
      text: existing != null && existing.configJson.isNotEmpty
          ? const JsonEncoder.withIndent('  ').convert(existing.configJson)
          : '{}',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'Register Provider Account'
                : 'Configure ${existing.displayName}',
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.dialogWidth(ctx, maxWidth: 480),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<ProviderChannel>(
                      initialValue: channel,
                      decoration: const InputDecoration(labelText: 'Channel *'),
                      items: [
                        for (final c in ProviderChannel.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text(c.apiValue.toUpperCase()),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => channel = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: providerNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Provider Adapter Name *',
                        hintText: 'e.g. exotel, gupshup, mock_telephony',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: displayNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Display Name *',
                        hintText: 'e.g. Exotel Cloud Telephony',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ProviderMode>(
                      initialValue: mode,
                      decoration: const InputDecoration(
                        labelText: 'Execution Mode *',
                      ),
                      items: [
                        for (final m in ProviderMode.values)
                          DropdownMenuItem(
                            value: m,
                            child: Text(m.apiValue.toUpperCase()),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => mode = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: configCtrl,
                      maxLines: 4,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Non-Secret Config JSON',
                        hintText: '{"caller_id": "+91...", "region": "in"}',
                      ),
                      validator: (v) {
                        final raw = (v ?? '').trim();
                        if (raw.isEmpty) return null;
                        try {
                          final decoded = jsonDecode(raw);
                          if (decoded is! Map<String, dynamic>) {
                            return 'Must be a JSON object';
                          }
                        } catch (_) {
                          return 'Invalid JSON format';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final rawJson = configCtrl.text.trim();
                final parsedConfig = rawJson.isEmpty
                    ? <String, dynamic>{}
                    : (jsonDecode(rawJson) as Map<String, dynamic>);
                final err = await cubit.saveProvider(
                  channel: channel,
                  providerName: providerNameCtrl.text.trim(),
                  displayName: displayNameCtrl.text.trim(),
                  mode: mode,
                  configJson: parsedConfig,
                );
                if (!ctx.mounted) return;
                if (err != null) {
                  showAppSnackBar(ctx, err, isError: true);
                  return;
                }
                Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    'Provider "${displayNameCtrl.text.trim()}" saved',
                  );
                }
              },
              child: const Text('Save Provider'),
            ),
          ],
        ),
      ),
    );
  }
}
