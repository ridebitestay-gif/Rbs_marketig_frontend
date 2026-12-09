import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../cubit/csv_import_cubit.dart';

class CsvUploadWizardScreen extends StatefulWidget {
  const CsvUploadWizardScreen({super.key});

  @override
  State<CsvUploadWizardScreen> createState() => _CsvUploadWizardScreenState();
}

class _CsvUploadWizardScreenState extends State<CsvUploadWizardScreen> {
  String _selectedSampleFile = 'hospital_contacts_pune_batch.csv';
  String _selectedCategoryId = '1';

  static const _sampleFiles = [
    'hospital_contacts_pune_batch.csv',
    'hotel_partners_maharashtra_q4.csv',
    'restaurant_highway_leads.csv',
    'driver_fleet_optin_dec2026.csv',
  ];

  static const _targetFields = [
    'organization_name',
    'contact_person',
    'mobile_number',
    'city',
    'contact_type',
    'source',
    'consent_status',
    'ignore_column',
  ];

  Future<void> _pickRealCsv(BuildContext context, String catName) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (file != null && context.mounted) {
        final bytes = await file.readAsBytes();
        if (!context.mounted) return;
        await context.read<CsvImportCubit>().uploadCsvMultipart(
          bytes: bytes,
          fileName: file.name,
          categoryId: _selectedCategoryId,
          categoryName: catName,
        );
        if (context.mounted) {
          showAppSnackBar(
            context,
            'Uploaded "${file.name}" via POST /contacts/import',
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          'File picker unavailable on this platform — use demo CSV below',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>().state.items;
    final csvState = context.watch<CsvImportCubit>().state;
    final session = csvState.session;
    final isMobile = Responsive.isMobile(context);

    final validCategoryId = categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (categories.isNotEmpty ? categories.first.id : '1');
    final selectedCat = categories
        .where((c) => c.id == validCategoryId)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'CSV Upload Wizard',
          subtitle:
              'Upload CSV (POST /contacts/import), map backend headers, and run validation before approval.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.push('/csv-preview'),
              icon: const Icon(Icons.preview_outlined, size: 18),
              label: const Text('Go to Validation Preview'),
            ),
          ],
        ),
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
                      'Active CSV: ${session?.fileName ?? _selectedSampleFile}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Expected headers: hospital_name / organization_name, contact_person, mobile_number, city, contact_type, source, consent_status',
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
                        ElevatedButton.icon(
                          onPressed: csvState.isUploading
                              ? null
                              : () => _pickRealCsv(
                                  context,
                                  selectedCat?.name ?? 'Hospitals',
                                ),
                          icon: const Icon(Icons.folder_open_rounded, size: 18),
                          label: Text(
                            csvState.isUploading
                                ? 'Uploading...'
                                : 'Browse .CSV File',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
                      isExpanded: true,
                      initialValue: validCategoryId,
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
                      context.read<CsvImportCubit>().startSampleSession(
                        fileName: _selectedSampleFile,
                        categoryId: validCategoryId,
                        categoryName: selectedCat?.name ?? 'Hospitals',
                      );
                      showAppSnackBar(
                        context,
                        'Loaded "$_selectedSampleFile" for column mapping',
                      );
                    },
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: const Text('Load Demo CSV Columns'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
                  'Map columns from ${session.fileName} to backend Contact schema.',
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
                                isExpanded: true,
                                initialValue:
                                    _targetFields.contains(entry.value)
                                    ? entry.value
                                    : _targetFields.first,
                                items: [
                                  for (final f in _targetFields)
                                    DropdownMenuItem(value: f, child: Text(f)),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    context
                                        .read<CsvImportCubit>()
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
                                  isExpanded: true,
                                  initialValue:
                                      _targetFields.contains(entry.value)
                                      ? entry.value
                                      : _targetFields.first,
                                  items: [
                                    for (final f in _targetFields)
                                      DropdownMenuItem(
                                        value: f,
                                        child: Text(f),
                                      ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      context
                                          .read<CsvImportCubit>()
                                          .updateColumnMapping(entry.key, v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/csv-preview'),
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
