import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class CreateCampaignWizardScreen extends ConsumerStatefulWidget {
  const CreateCampaignWizardScreen({super.key});

  @override
  ConsumerState<CreateCampaignWizardScreen> createState() =>
      _CreateCampaignWizardScreenState();
}

class _CreateCampaignWizardScreenState
    extends ConsumerState<CreateCampaignWizardScreen> {
  int _step = 0;
  final _nameCtrl = TextEditingController(
    text: 'Pune Clinic & Hospital Outreach Batch 2',
  );
  String _categoryId = 'cat_hosp';
  String _voiceId = 'voc_01';
  String _ivrId = 'ivr_hosp';
  String _contactBatch = 'hospital_contacts_pune_batch.csv (Validated)';
  String _scheduleDate = '2026-12-08';
  String _startTime = '10:00 AM';
  String _endTime = '05:00 PM';
  int _maxAttempts = 2;
  final int _retryInterval = 45;
  int _maxConcurrent = 5;
  bool _autoStop = true;
  bool _complianceConfirmed = true;
  final Set<String> _days = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'};

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final voices = ref.watch(voiceLibraryProvider);
    final ivrFlows = ref.watch(ivrFlowsProvider);
    final contacts = ref.watch(contactsProvider);

    final selectedCat =
        categories.where((c) => c.id == _categoryId).firstOrNull ??
        categories.first;
    final eligibleInCat = contacts
        .where(
          (c) => c.categoryName == selectedCat.name && c.isEligibleForCalling,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Create Calling Campaign',
          subtitle:
              'Multi-step campaign wizard with compliance check, Marathi voice asset, IVR flow & concurrency limits.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/campaigns'),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back to Campaigns'),
            ),
          ],
        ),
        SaasCard(
          child: Stepper(
            physics: const ClampingScrollPhysics(),
            currentStep: _step,
            onStepTapped: (i) => setState(() => _step = i),
            onStepContinue: () {
              if (_step < 3) {
                setState(() => _step += 1);
              } else {
                _launchCampaign(selectedCat, voices, ivrFlows);
              }
            },
            onStepCancel: () {
              if (_step > 0) setState(() => _step -= 1);
            },
            controlsBuilder: (ctx, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton(
                      onPressed: details.onStepContinue,
                      child: Text(
                        _step == 3 ? 'Create & Schedule Campaign' : 'Continue',
                      ),
                    ),
                    if (_step > 0)
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Previous'),
                      ),
                  ],
                ),
              );
            },
            steps: [
              Step(
                title: const Text('Campaign Basics & Audience'),
                isActive: _step >= 0,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Campaign Name *',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Partner Category',
                      ),
                      items: [
                        for (final c in categories)
                          DropdownMenuItem(
                            value: c.id,
                            child: Text(
                              c.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _categoryId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _contactBatch,
                      decoration: const InputDecoration(
                        labelText: 'Validated Contact List',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'hospital_contacts_pune_batch.csv (Validated)',
                          child: Text(
                            'hospital_contacts_pune_batch.csv (Validated)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'hotel_stays_maharashtra.csv (Validated)',
                          child: Text(
                            'hotel_stays_maharashtra.csv (Validated)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'pune_drivers_optin.csv (Validated)',
                          child: Text(
                            'pune_drivers_optin.csv (Validated)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _contactBatch = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Verified Calling-Eligible Contacts in ${selectedCat.name}: $eligibleInCat (demo records)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Step(
                title: const Text('Marathi Voice & IVR Flow'),
                isActive: _step >= 1,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _voiceId,
                      decoration: const InputDecoration(
                        labelText: 'Voice Recording Asset',
                      ),
                      items: [
                        for (final v in voices)
                          DropdownMenuItem(
                            value: v.id,
                            child: Text(
                              '${v.title} (${v.durationSeconds}s)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _voiceId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _ivrId,
                      decoration: const InputDecoration(
                        labelText: 'IVR DTMF Response Flow',
                      ),
                      items: [
                        for (final f in ivrFlows)
                          DropdownMenuItem(
                            value: f.id,
                            child: Text(
                              f.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _ivrId = v);
                      },
                    ),
                  ],
                ),
              ),
              Step(
                title: const Text('Calling Schedule & Concurrency'),
                isActive: _step >= 2,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 180,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime(2026, 12, 8),
                                firstDate: DateTime(2026, 1, 1),
                                lastDate: DateTime(2028, 12, 31),
                              );
                              if (picked != null) {
                                setState(() {
                                  _scheduleDate =
                                      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(_scheduleDate),
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: context,
                                initialTime: const TimeOfDay(
                                  hour: 10,
                                  minute: 0,
                                ),
                              );
                              if (t != null && context.mounted) {
                                setState(() => _startTime = t.format(context));
                              }
                            },
                            icon: const Icon(Icons.access_time, size: 16),
                            label: Text('Start: $_startTime'),
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: context,
                                initialTime: const TimeOfDay(
                                  hour: 17,
                                  minute: 0,
                                ),
                              );
                              if (t != null && context.mounted) {
                                setState(() => _endTime = t.format(context));
                              }
                            },
                            icon: const Icon(Icons.access_time, size: 16),
                            label: Text('End: $_endTime'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Allowed Calling Days',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final day in [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ])
                          FilterChip(
                            label: Text(day),
                            selected: _days.contains(day),
                            onSelected: (sel) {
                              setState(() {
                                if (sel) {
                                  _days.add(day);
                                } else {
                                  _days.remove(day);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Max Concurrent Calls: $_maxConcurrent'),
                    Slider(
                      value: _maxConcurrent.toDouble(),
                      min: 1,
                      max: 20,
                      divisions: 19,
                      label: '$_maxConcurrent',
                      onChanged: (v) =>
                          setState(() => _maxConcurrent = v.round()),
                    ),
                    Text(
                      'Max Retry Attempts: $_maxAttempts (Interval: $_retryInterval min)',
                    ),
                    Slider(
                      value: _maxAttempts.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: '$_maxAttempts',
                      onChanged: (v) =>
                          setState(() => _maxAttempts = v.round()),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _autoStop,
                      onChanged: (v) => setState(() => _autoStop = v),
                      title: const Text('Automatically Stop on Completion'),
                    ),
                  ],
                ),
              ),
              Step(
                title: const Text('Compliance Check & Launch'),
                isActive: _step >= 3,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_user, color: AppColors.success),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pre-flight Check Passed: DND Scrubbing Active • Consent Proof Required • Mock Queue Engine Ready (No real calls will be placed).',
                              style: TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _complianceConfirmed,
                      onChanged: (v) =>
                          setState(() => _complianceConfirmed = v ?? false),
                      title: const Text(
                        'Confirm TRAI Consent & Approved Caller ID Policy',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _launchCampaign(
    CategoryModel cat,
    List<VoiceAssetModel> voices,
    List<IvrFlowModel> ivrFlows,
  ) {
    if (_nameCtrl.text.trim().isEmpty) {
      showAppSnackBar(context, 'Enter a campaign name', isError: true);
      return;
    }
    if (!_complianceConfirmed) {
      showAppSnackBar(
        context,
        'Please confirm compliance policy before creating campaign',
        isError: true,
      );
      return;
    }
    final voice =
        voices.where((v) => v.id == _voiceId).firstOrNull ?? voices.first;
    final ivr =
        ivrFlows.where((f) => f.id == _ivrId).firstOrNull ?? ivrFlows.first;

    final newCampaign = CampaignModel(
      id: 'cmp_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      categoryId: cat.id,
      categoryName: cat.name,
      contactListLabel: _contactBatch,
      voiceAssetId: voice.id,
      voiceTitle: voice.fileName,
      ivrFlowId: ivr.id,
      ivrFlowName: ivr.name,
      status: CampaignStatus.scheduled,
      totalContacts: 250,
      eligibleContacts: 215,
      completedCalls: 0,
      answeredCalls: 0,
      interestedLeads: 0,
      failedCalls: 0,
      startTime: _startTime,
      endTime: _endTime,
      scheduleDate: _scheduleDate,
      allowedDays: _days.toList(),
      maxAttempts: _maxAttempts,
      retryIntervalMinutes: _retryInterval,
      maxConcurrentCalls: _maxConcurrent,
      complianceApproved: true,
      autoStopOnComplete: _autoStop,
      estimatedCostInr: 107.5,
    );

    ref.read(campaignsProvider.notifier).addCampaign(newCampaign);
    showAppSnackBar(context, 'Campaign "${newCampaign.name}" created!');
    context.go('/campaigns/${newCampaign.id}');
  }
}
