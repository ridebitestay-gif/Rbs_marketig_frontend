import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class SystemSettingsScreen extends ConsumerStatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  ConsumerState<SystemSettingsScreen> createState() =>
      _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends ConsumerState<SystemSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _orgCtrl;
  late TextEditingController _capCtrl;
  late TextEditingController _creditCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(systemSettingsProvider);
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
    final s = ref.watch(systemSettingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'System Settings',
          subtitle:
              'Organization defaults, TRAI calling window, compliance enforcement, and sandbox simulation controls.',
        ),
        Form(
          key: _formKey,
          child: SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  onChanged: (v) => ref
                      .read(systemSettingsProvider.notifier)
                      .update(s.copyWith(enforceStrictConsent: v)),
                  title: const Text('Enforce Strict Opt-In Consent'),
                  subtitle: const Text(
                    'Reject contacts without documented Consent Proof before campaign queuing.',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.enforceDndScrubbing,
                  onChanged: (v) => ref
                      .read(systemSettingsProvider.notifier)
                      .update(s.copyWith(enforceDndScrubbing: v)),
                  title: const Text(
                    'Enforce Pre-Call DND & Suppression Scrubbing',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.requireRecordingDisclosure,
                  onChanged: (v) => ref
                      .read(systemSettingsProvider.notifier)
                      .update(s.copyWith(requireRecordingDisclosure: v)),
                  title: const Text('Require Recording Disclosure Notice'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.mockSimulationMode,
                  onChanged: (v) => ref
                      .read(systemSettingsProvider.notifier)
                      .update(s.copyWith(mockSimulationMode: v)),
                  title: const Text('Frontend Mock Sandbox Mode'),
                  subtitle: const Text(
                    'Keeps all operations local with zero real telephony/SMS/WhatsApp calls.',
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      ref
                          .read(systemSettingsProvider.notifier)
                          .update(
                            s.copyWith(
                              organizationName: _orgCtrl.text.trim(),
                              dailyCallCap: int.parse(_capCtrl.text.trim()),
                              autoPauseCreditThresholdInr: double.parse(
                                _creditCtrl.text.trim(),
                              ),
                            ),
                          );
                      showAppSnackBar(
                        context,
                        'System settings saved to local state',
                      );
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
