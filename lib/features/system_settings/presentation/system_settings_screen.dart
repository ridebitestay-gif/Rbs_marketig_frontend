import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../../utils/api_constants.dart';
import '../cubit/system_settings_cubit.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _orgCtrl;
  late TextEditingController _capCtrl;
  late TextEditingController _creditCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<SystemSettingsCubit>().state;
    _orgCtrl = TextEditingController(text: s.organizationName);
    _capCtrl = TextEditingController(text: '${s.dailyCallCap}');
    _creditCtrl = TextEditingController(
      text: s.autoPauseCreditThresholdInr.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _orgCtrl.dispose();
    _capCtrl.dispose();
    _creditCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SystemSettingsCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'System Settings',
          subtitle:
              'Organization defaults, TRAI calling window, endpoint configuration, and compliance guardrails.',
        ),
        Form(
          key: _formKey,
          child: SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Backend API & Socket Configuration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API Base URL: ${ApiConstants.baseUrl}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        'Socket.IO URL: ${ApiConstants.socketUrl}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        'Media Base URL: ${ApiConstants.mediaBaseUrl}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Organization & Capacity Controls',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _orgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Organization Legal Name *',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: TextFormField(
                        controller: _capCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Daily Global Call Cap',
                        ),
                        validator: (v) => int.tryParse(v ?? '') == null
                            ? 'Enter number'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: TextFormField(
                        controller: _creditCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Auto-Pause Credit Threshold (₹)',
                        ),
                        validator: (v) => double.tryParse(v ?? '') == null
                            ? 'Enter amount'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 10),
                const Text(
                  'Compliance & Safety Guardrails',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.enforceStrictConsent,
                  onChanged: (v) => context.read<SystemSettingsCubit>().update(
                    s.copyWith(enforceStrictConsent: v),
                  ),
                  title: const Text('Enforce Strict Opt-In Consent'),
                  subtitle: const Text(
                    'Reject contacts without verified consent_status=approved.',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.enforceDndScrubbing,
                  onChanged: (v) => context.read<SystemSettingsCubit>().update(
                    s.copyWith(enforceDndScrubbing: v),
                  ),
                  title: const Text(
                    'Enforce Pre-Call DND & Suppression Scrubbing',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.requireRecordingDisclosure,
                  onChanged: (v) => context.read<SystemSettingsCubit>().update(
                    s.copyWith(requireRecordingDisclosure: v),
                  ),
                  title: const Text('Require Recording Disclosure Notice'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.mockSimulationMode,
                  onChanged: (v) => context.read<SystemSettingsCubit>().update(
                    s.copyWith(mockSimulationMode: v),
                  ),
                  title: const Text('Mock Fallback Enabled'),
                  subtitle: const Text(
                    'Uses local mock data automatically if ${ApiConstants.baseUrl} is unreachable.',
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      context.read<SystemSettingsCubit>().update(
                        s.copyWith(
                          organizationName: _orgCtrl.text.trim(),
                          dailyCallCap: int.parse(_capCtrl.text.trim()),
                          autoPauseCreditThresholdInr: double.parse(
                            _creditCtrl.text.trim(),
                          ),
                        ),
                      );
                      showAppSnackBar(context, 'System settings saved');
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Save System Settings'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Default Calling Window: ${s.defaultWindowStart} – ${s.defaultWindowEnd} (${s.defaultTimezone})',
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
}
