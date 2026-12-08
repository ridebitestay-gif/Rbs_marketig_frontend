import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class CsvUploadWizardScreen extends ConsumerStatefulWidget {
  const CsvUploadWizardScreen({super.key});

  @override
  ConsumerState<CsvUploadWizardScreen> createState() =>
      _CsvUploadWizardScreenState();
}

class _CsvUploadWizardScreenState extends ConsumerState<CsvUploadWizardScreen> {
  String _selectedSampleFile = 'hospital_contacts_pune_batch.csv';
  String _selectedCategoryId = 'cat_hosp';

  static const _sampleFiles = [
    'hospital_contacts_pune_batch.csv',
    'hotel_partners_maharashtra_q4.csv',
    'restaurant_highway_leads.csv',
    'driver_fleet_optin_dec2026.csv',
  ];

  static const _targetFields = [
    'business_name',
    'contact_person',
    'mobile_number',
    'city',
    'contact_type',
    'source',
    'consent_status',
    'consent_proof',
    'ignore_column',
  ];

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final session = ref.watch(csvImportProvider);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'CSV Upload Wizard',
          subtitle:
              'Upload partner CSV lists, map columns, and run TRAI consent + DND validation before importing.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/csv-preview'),
              icon: const Icon(Icons.preview_outlined, size: 18),
              label: const Text('Go to Validation Preview'),
            ),
          ],
        ),
        // Step 1: Select File & Category
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      '1',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Select CSV File & Target Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_upload_outlined,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Selected File: $_selectedSampleFile',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Mock File Picker: Choose a realistic RideBiteStay CSV dataset or simulate upload.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final file in _sampleFiles)
                          ChoiceChip(
                            label: Text(file),
                            selected: _selectedSampleFile == file,
                            onSelected: (_) {
                              setState(() => _selectedSampleFile = file);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 280,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Assign Category *',
                      ),
                      items: [
                        for (final c in categories)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedCategoryId = v);
                      },
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final cat = categories
                          .where((c) => c.id == _selectedCategoryId)
                          .firstOrNull;
                      ref
                          .read(csvImportProvider.notifier)
                          .startNewSession(
                            fileName: _selectedSampleFile,
                            categoryId: _selectedCategoryId,
                            categoryName: cat?.name ?? 'Hospitals',
                          );
                      showAppSnackBar(
                        context,
                        'Loaded "$_selectedSampleFile" for column mapping',
                      );
                    },
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: const Text('Load CSV Columns'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Step 2: Column Mapping
        if (session != null)
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        '2',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'CSV Column Mapping',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Map columns from ${session.fileName} to RideBiteStay Contact schema.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                for (final entry in session.columnMapping.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: entry.value,
                                items: [
                                  for (final f in _targetFields)
                                    DropdownMenuItem(value: f, child: Text(f)),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    ref
                                        .read(csvImportProvider.notifier)
                                        .updateColumnMapping(entry.key, v);
                                  }
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: DropdownButtonFormField<String>(
                                  initialValue: entry.value,
                                  items: [
                                    for (final f in _targetFields)
                                      DropdownMenuItem(
                                        value: f,
                                        child: Text(f),
                                      ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      ref
                                          .read(csvImportProvider.notifier)
                                          .updateColumnMapping(entry.key, v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.policy_outlined,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Compliance Rule: Presence of a phone number in CSV does not equal promotional calling permission. Consent Proof & DND scrubbing are mandatory.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/csv-preview'),
                    icon: const Icon(Icons.fact_check_outlined, size: 18),
                    label: const Text('Validate & Preview Contacts'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
