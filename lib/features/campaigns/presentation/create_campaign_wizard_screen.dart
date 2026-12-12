import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../consent_dnd/cubit/consent_dnd_cubit.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../../ivr_builder/cubit/ivr_builder_cubit.dart';
import '../../provider_settings/cubit/providers_cubit.dart';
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
  static String _fmtDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  int _step = 0;
  final _nameCtrl = TextEditingController();
  String? _categoryId;
  String? _voiceId;
  String? _ivrId;
  String? _providerId;
  late String _startDate = _fmtDate(DateTime.now());
  late String _endDate = _fmtDate(DateTime.now().add(const Duration(days: 7)));
  String _windowStart = '09:00:00';
  String _windowEnd = '21:00:00';
  int _maxAttempts = 2;
  final int _retryInterval = 60;
  int _maxConcurrent = 2;
  int _callsPerSecond = 1;
  bool _complianceConfirmed = true;
  bool _isSubmitting = false;
  final Set<String> _days = {'mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<CategoriesCubit>().loadCategories();
      context.read<ContactsCubit>().loadContacts();
      context.read<VoiceLibraryCubit>().loadVoiceAssets();
      context.read<IvrBuilderCubit>().loadFlows();
      context.read<ProvidersCubit>().loadProviders();
    });
  }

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
    final telephonyProviders = context
        .watch<ProvidersCubit>()
        .state
        .items
        .where((p) => p.channel == ProviderChannel.telephony)
        .toList();

    if (categories.isEmpty || voices.isEmpty || ivrFlows.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Create Calling Campaign',
            subtitle:
                'Requires at least 1 Category, 1 Voice Asset, and 1 IVR Flow from the backend.',
            actions: [
              OutlinedButton.icon(
                onPressed: () {
                  context.read<CategoriesCubit>().loadCategories();
                  context.read<ContactsCubit>().loadContacts();
                  context.read<VoiceLibraryCubit>().loadVoiceAssets();
                  context.read<IvrBuilderCubit>().loadFlows();
                },
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back, size: 17),
                label: const Text('Back'),
              ),
            ],
          ),
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Complete Setup Steps Before Launching Campaign',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Categories: ${categories.length} • Voice Assets: ${voices.length} • IVR Flows: ${ivrFlows.length}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (categories.isEmpty)
                      ElevatedButton.icon(
                        onPressed: () => context.push('/categories'),
                        icon: const Icon(Icons.category_outlined, size: 18),
                        label: const Text('1. Create Category'),
                      ),
                    if (voices.isEmpty)
                      ElevatedButton.icon(
                        onPressed: () => context.push('/voice-library'),
                        icon: const Icon(Icons.audio_file_outlined, size: 18),
                        label: const Text('2. Upload Voice Recording'),
                      ),
                    if (ivrFlows.isEmpty)
                      ElevatedButton.icon(
                        onPressed: () => context.push('/ivr-builder'),
                        icon: const Icon(Icons.account_tree_outlined, size: 18),
                        label: const Text('3. Create IVR Flow'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    final safeCategoryId =
        (_categoryId != null && categories.any((c) => c.id == _categoryId))
        ? _categoryId!
        : categories.first.id;
    final safeVoiceId =
        (_voiceId != null && voices.any((v) => v.id == _voiceId))
        ? _voiceId!
        : voices.first.id;
    final safeIvrId = (_ivrId != null && ivrFlows.any((f) => f.id == _ivrId))
        ? _ivrId!
        : ivrFlows.first.id;
    final safeProviderId =
        (_providerId != null &&
            telephonyProviders.any((p) => p.id == _providerId))
        ? _providerId!
        : (telephonyProviders.isNotEmpty ? telephonyProviders.first.id : '1');

    final selectedCat = categories.firstWhere((c) => c.id == safeCategoryId);
    final categoryContacts = contacts
        .where(
          (c) =>
              c.categoryId == safeCategoryId ||
              c.categoryName == selectedCat.name,
        )
        .toList();
    final eligibleContacts = categoryContacts
        .where((c) => c.isEligibleForCalling)
        .toList();
    final pendingContacts = categoryContacts
        .where(
          (c) =>
              c.consentStatus == ConsentStatus.pending &&
              !c.isDnd &&
              !c.isSuppressed,
        )
        .toList();

    final otherCategoriesWithEligible = [
      for (final cat in categories)
        if (cat.id != safeCategoryId)
          (
            cat: cat,
            count: contacts
                .where(
                  (c) =>
                      (c.categoryId == cat.id || c.categoryName == cat.name) &&
                      c.isEligibleForCalling,
                )
                .length,
          ),
    ].where((e) => e.count > 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Create Calling Campaign',
          subtitle: 'Submits campaign payload via POST /api/v1/campaigns.',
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
                  voices.firstWhere((v) => v.id == safeVoiceId),
                  ivrFlows.firstWhere((f) => f.id == safeIvrId),
                  safeProviderId,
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
                      onPressed: _isSubmitting ? null : details.onStepContinue,
                      child: Text(
                        _step == 3
                            ? (_isSubmitting
                                  ? 'Creating...'
                                  : 'Create Campaign')
                            : 'Continue',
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
                        hintText: 'e.g., Hospital Partnership Campaign',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: safeCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Partner Category *',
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
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Eligible Contacts (Consent Approved): ${eligibleContacts.length} • Pending Consent: ${pendingContacts.length} • Total in ${selectedCat.name}: ${categoryContacts.length}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: eligibleContacts.isNotEmpty
                                ? AppColors.success
                                : AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              context.read<ContactsCubit>().loadContacts(),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Refresh Contacts'),
                        ),
                      ],
                    ),
                    if (eligibleContacts.isEmpty &&
                        otherCategoriesWithEligible.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Tip: Approved contacts exist in: ${otherCategoriesWithEligible.map((e) => '${e.cat.name} (${e.count})').join(', ')}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                    if (pendingContacts.isNotEmpty ||
                        eligibleContacts.isEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (pendingContacts.isNotEmpty)
                            ElevatedButton.icon(
                              onPressed: () => _approvePendingContacts(
                                context,
                                pendingContacts,
                              ),
                              icon: const Icon(
                                Icons.verified_user_outlined,
                                size: 17,
                              ),
                              label: Text(
                                'Approve Pending Consent (${pendingContacts.length})',
                              ),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => context.push('/csv-import'),
                            icon: const Icon(
                              Icons.upload_file_rounded,
                              size: 17,
                            ),
                            label: const Text('Import CSV Numbers'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.push('/contacts'),
                            icon: const Icon(Icons.contacts_outlined, size: 17),
                            label: const Text('Open Contacts'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Step(
                title: const Text('Voice, IVR & Provider'),
                isActive: _step >= 1,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: safeVoiceId,
                      decoration: const InputDecoration(
                        labelText: 'Voice Recording Asset *',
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
                        labelText: 'IVR DTMF Response Flow *',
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
                    if (telephonyProviders.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: safeProviderId,
                        decoration: const InputDecoration(
                          labelText: 'Telephony Provider Account',
                        ),
                        items: [
                          for (final p in telephonyProviders)
                            DropdownMenuItem(
                              value: p.id,
                              child: Text(
                                '${p.displayName} (${p.mode.apiValue})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _providerId = v);
                        },
                      ),
                    ],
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
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2025, 1, 1),
                              lastDate: DateTime(2030, 12, 31),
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
                              initialDate: DateTime.now().add(
                                const Duration(days: 7),
                              ),
                              firstDate: DateTime(2025, 1, 1),
                              lastDate: DateTime(2030, 12, 31),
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
                  ],
                ),
              ),
              Step(
                title: const Text('Compliance Check & Create'),
                isActive: _step >= 3,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Category: ${selectedCat.name} • Eligible Contacts: ${eligibleContacts.length} • Pending Consent: ${pendingContacts.length}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (eligibleContacts.isEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pendingContacts.isNotEmpty
                                  ? '${pendingContacts.length} contact(s) in ${selectedCat.name} are still "pending" consent. Approve consent below before creating the campaign.'
                                  : 'No contacts found in ${selectedCat.name} yet. Import numbers or switch category in Step 1.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (pendingContacts.isNotEmpty)
                                  ElevatedButton.icon(
                                    onPressed: () => _approvePendingContacts(
                                      context,
                                      pendingContacts,
                                    ),
                                    icon: const Icon(
                                      Icons.verified_user_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      'Approve Pending (${pendingContacts.length})',
                                    ),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/csv-import'),
                                  icon: const Icon(
                                    Icons.upload_file_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Import CSV Numbers'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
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

  Future<void> _approvePendingContacts(
    BuildContext context,
    List<ContactModel> pendingContacts,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Approve Voice Consent for ${pendingContacts.length} Contacts?',
      message:
          'Updates consent_status=approved via POST /consents so these contacts can be dialed by this campaign.',
      confirmLabel: 'Approve (${pendingContacts.length})',
    );
    if (!ok || !context.mounted) return;
    final (count, err) = await context
        .read<ConsentDndCubit>()
        .approveContactsBulk([for (final c in pendingContacts) c.id]);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      err != null
          ? 'Approved $count contacts ($err)'
          : 'Approved voice consent for $count contacts!',
      isError: count == 0 && err != null,
    );
  }

  Future<void> _launchCampaign(
    CategoryModel cat,
    VoiceAssetModel voice,
    IvrFlowModel ivr,
    String providerId,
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
    final contactIds = [
      for (final c in eligibleContacts)
        if (int.tryParse(c.id) != null) int.parse(c.id),
    ];
    if (contactIds.isEmpty) {
      showAppSnackBar(
        context,
        'No approved/eligible contacts found in ${cat.name}',
        isError: true,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final newCampaign = CampaignModel(
      id: '',
      name: _nameCtrl.text.trim(),
      categoryId: cat.id,
      categoryName: cat.name,
      voiceAssetId: voice.id,
      voiceTitle: voice.fileName,
      ivrFlowId: ivr.id,
      ivrFlowName: ivr.name,
      providerAccountId: providerId,
      status: CampaignStatus.draft,
      complianceStatus: ComplianceStatus.pending,
      totalContacts: contactIds.length,
      eligibleContacts: contactIds.length,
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
      estimatedCostInr: 0,
    );

    final (created, err) = await context.read<CampaignsCubit>().createCampaign(
      newCampaign,
      contactIds: contactIds,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
      return;
    }
    showAppSnackBar(
      context,
      'Campaign "${created?.name ?? _nameCtrl.text}" created!',
    );
    if (created != null) {
      context.pushReplacement('/campaigns/${created.id}');
    } else {
      context.pop();
    }
  }
}
