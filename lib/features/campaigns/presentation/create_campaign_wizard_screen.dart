import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../../ivr_builder/cubit/ivr_builder_cubit.dart';
import '../../voice_library/cubit/voice_library_cubit.dart';
import '../cubit/campaigns_cubit.dart';

class CreateCampaignWizardScreen extends StatefulWidget {
  const CreateCampaignWizardScreen({super.key});

  @override
  State<CreateCampaignWizardScreen> createState() =>
      _CreateCampaignWizardScreenState();
}

class _CreateCampaignWizardScreenState
    extends State<CreateCampaignWizardScreen> {
  int _step = 0;
  final _nameCtrl = TextEditingController(
    text: 'Pune Clinic & Hospital Outreach Batch 2',
  );
  String _categoryId = '1';
  String _voiceId = '1';
  String _ivrId = '1';
  String _contactBatch = 'hospital_contacts_pune_batch.csv (Validated)';
  String _startDate = '2026-12-10';
  String _endDate = '2026-12-20';
  String _windowStart = '10:00:00';
  String _windowEnd = '17:00:00';
  int _maxAttempts = 2;
  final int _retryInterval = 60;
  int _maxConcurrent = 2;
  int _callsPerSecond = 1;
  bool _autoStop = true;
  bool _complianceConfirmed = true;
  final Set<String> _days = {'mon', 'tue', 'wed', 'thu', 'fri', 'sat'};

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>().state.items;
    final voices = context.watch<VoiceLibraryCubit>().state.items;
    final ivrFlows = context.watch<IvrBuilderCubit>().state.flows;
    final contacts = context.watch<ContactsCubit>().state.items;

    final safeCategoryId = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : (categories.isNotEmpty ? categories.first.id : '1');
    final safeVoiceId = voices.any((v) => v.id == _voiceId)
        ? _voiceId
        : (voices.isNotEmpty ? voices.first.id : '1');
    final safeIvrId = ivrFlows.any((f) => f.id == _ivrId)
        ? _ivrId
        : (ivrFlows.isNotEmpty ? ivrFlows.first.id : '1');

    final selectedCat =
        categories.where((c) => c.id == safeCategoryId).firstOrNull ??
        categories.first;
    final eligibleContacts = contacts
        .where(
          (c) => c.categoryName == selectedCat.name && c.isEligibleForCalling,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Create Calling Campaign',
          subtitle:
              'Creates campaign via POST /api/v1/campaigns with exact schedule, concurrency, and compliance fields.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back'),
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
                _launchCampaign(
                  selectedCat,
                  voices,
                  ivrFlows,
                  eligibleContacts,
                );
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
                      initialValue: safeCategoryId,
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
                      'Verified Calling-Eligible Contacts in ${selectedCat.name}: ${eligibleContacts.length}',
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
                      initialValue: safeVoiceId,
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
                      initialValue: safeIvrId,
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
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime(2026, 12, 10),
                              firstDate: DateTime(2026, 1, 1),
                              lastDate: DateTime(2028, 12, 31),
                            );
                            if (picked != null) {
                              setState(() {
                                _startDate =
                                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              });
                            }
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text('Start: $_startDate'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime(2026, 12, 20),
                              firstDate: DateTime(2026, 1, 1),
                              lastDate: DateTime(2028, 12, 31),
                            );
                            if (picked != null) {
                              setState(() {
                                _endDate =
                                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              });
                            }
                          },
                          icon: const Icon(Icons.event, size: 16),
                          label: Text('End: $_endDate'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(hour: 10, minute: 0),
                            );
                            if (t != null) {
                              setState(() {
                                _windowStart =
                                    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
                              });
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text('From: $_windowStart'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(hour: 17, minute: 0),
                            );
                            if (t != null) {
                              setState(() {
                                _windowEnd =
                                    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
                              });
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text('To: $_windowEnd'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Allowed Calling Days (mon..sun)',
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
                          'mon',
                          'tue',
                          'wed',
                          'thu',
                          'fri',
                          'sat',
                          'sun',
                        ])
                          FilterChip(
                            label: Text(day.toUpperCase()),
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
                    Text(
                      'Max Concurrent Calls: $_maxConcurrent (CPS: $_callsPerSecond)',
                    ),
                    Slider(
                      value: _maxConcurrent.toDouble(),
                      min: 1,
                      max: 20,
                      divisions: 19,
                      label: '$_maxConcurrent',
                      onChanged: (v) =>
                          setState(() => _maxConcurrent = v.round()),
                    ),
                    Text('Calls Per Second (CPS): $_callsPerSecond'),
                    Slider(
                      value: _callsPerSecond.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$_callsPerSecond',
                      onChanged: (v) =>
                          setState(() => _callsPerSecond = v.round()),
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
                              'Pre-flight Check Ready: POST /campaigns/:id/validate enforces voice_asset_id, ivr_flow_id, and consent_status=approved.',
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

  Future<void> _launchCampaign(
    CategoryModel cat,
    List<VoiceAssetModel> voices,
    List<IvrFlowModel> ivrFlows,
    List<ContactModel> eligibleContacts,
  ) async {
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

    final contactIds = [
      for (final c in eligibleContacts)
        if (int.tryParse(c.id) != null) int.parse(c.id),
    ];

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
      providerAccountId: '1',
      status: CampaignStatus.scheduled,
      complianceStatus: ComplianceStatus.approved,
      totalContacts: eligibleContacts.isEmpty ? 250 : eligibleContacts.length,
      eligibleContacts: eligibleContacts.isEmpty
          ? 215
          : eligibleContacts.length,
      completedCalls: 0,
      answeredCalls: 0,
      interestedLeads: 0,
      failedCalls: 0,
      startDate: _startDate,
      endDate: _endDate,
      windowStartTime: _windowStart,
      windowEndTime: _windowEnd,
      allowedDays: _days.toList(),
      maxAttempts: _maxAttempts,
      retryIntervalMinutes: _retryInterval,
      maxConcurrentCalls: _maxConcurrent,
      callsPerSecond: _callsPerSecond,
      autoStopOnComplete: _autoStop,
      estimatedCostInr: 107.5,
    );

    final created = await context.read<CampaignsCubit>().createCampaign(
      newCampaign,
      contactIds: contactIds.isEmpty ? const [1, 2, 3] : contactIds,
    );
    if (!mounted) return;
    showAppSnackBar(context, 'Campaign "${created.name}" created!');
    context.pushReplacement('/campaigns/${created.id}');
  }
}
