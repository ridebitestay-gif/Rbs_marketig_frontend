import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../../utils/csv_number_parser.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../cubit/csv_import_cubit.dart';

class CsvUploadWizardScreen extends StatefulWidget {
  const CsvUploadWizardScreen({super.key});

  @override
  State<CsvUploadWizardScreen> createState() => _CsvUploadWizardScreenState();
}

class _CsvUploadWizardScreenState extends State<CsvUploadWizardScreen> {
  String? _selectedCategoryId;
  bool _markConsentApproved = false;
  final _numbersCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CategoriesCubit>().loadCategories();
    });
  }

  @override
  void dispose() {
    _numbersCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadCsv(
    BuildContext context,
    String categoryId,
    String categoryName,
  ) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );
      if (file == null || !context.mounted) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;

      final err = await context.read<CsvImportCubit>().uploadCsvMultipart(
        bytes: bytes,
        fileName: file.name,
        categoryId: categoryId,
        categoryName: categoryName,
        markConsentApproved: _markConsentApproved,
      );
      if (!context.mounted) return;
      if (err != null) {
        showAppSnackBar(context, err, isError: true);
      } else {
        showAppSnackBar(
          context,
          'Uploaded "${file.name}" for validation preview',
        );
        context.push('/csv-preview');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, 'File selection failed: $e', isError: true);
      }
    }
  }

  Future<void> _uploadPastedNumbers(
    BuildContext context,
    String categoryId,
    String categoryName,
  ) async {
    final raw = _numbersCtrl.text.trim();
    if (raw.isEmpty) {
      showAppSnackBar(
        context,
        'Enter comma-separated phone numbers first',
        isError: true,
      );
      return;
    }
    final err = await context.read<CsvImportCubit>().uploadRawNumbersText(
      rawNumbersText: raw,
      categoryId: categoryId,
      categoryName: categoryName,
      markConsentApproved: _markConsentApproved,
    );
    if (!context.mounted) return;
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
    } else {
      showAppSnackBar(
        context,
        'Formatted & uploaded numbers for validation preview',
      );
      context.push('/csv-preview');
    }
  }

  @override
  Widget build(BuildContext context) {
    final catState = context.watch<CategoriesCubit>().state;
    final categories = catState.items;
    final csvState = context.watch<CsvImportCubit>().state;
    final session = csvState.session;
    final isMobile = Responsive.isMobile(context);

    final validCategoryId =
        (_selectedCategoryId != null &&
            categories.any((c) => c.id == _selectedCategoryId))
        ? _selectedCategoryId!
        : (categories.isNotEmpty ? categories.first.id : '');
    final selectedCat = categories
        .where((c) => c.id == validCategoryId)
        .firstOrNull;
    final detectedCount = _numbersCtrl.text.trim().isEmpty
        ? 0
        : CsvNumberParser.extractPhoneNumbers(_numbersCtrl.text).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'CSV Upload Wizard',
          subtitle:
              'Upload structured .csv OR comma-separated numbers-only files via POST /contacts/import.',
          actions: [
            if (session != null)
              OutlinedButton.icon(
                onPressed: () => context.push('/csv-preview'),
                icon: const Icon(Icons.preview_outlined, size: 18),
                label: const Text('Last Validation Preview'),
              ),
          ],
        ),
        if (catState.isLoading)
          const LoadingStateWidget(message: 'Loading categories...')
        else if (categories.isEmpty)
          EmptyStateWidget(
            icon: Icons.category_outlined,
            title: 'No categories available',
            message: 'Create a category before importing contacts.',
            actionLabel: 'Open Categories',
            onAction: () => context.push('/categories'),
          )
        else ...[
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Step 1: Select Target Category & Consent Option',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: isMobile ? double.infinity : 340,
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
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _markConsentApproved,
                  onChanged: (v) => setState(() => _markConsentApproved = v),
                  title: const Text(
                    'Approve Calling Consent for Imported Numbers (Required to Dial)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: const Text(
                    'Turn this ON when uploading verified opt-in or test numbers so consent_status is set to "approved". If OFF, contacts stay "pending" and must be approved before creating a campaign.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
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
                      const Text(
                        'Supports Full CSV OR Numbers-Only CSV (.csv / .txt)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Comma-separated numbers (e.g. 9876543210, 9876543211) or line-by-line numbers are automatically normalized into backend CSV headers before upload.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: csvState.isUploading
                            ? null
                            : () => _pickAndUploadCsv(
                                context,
                                validCategoryId,
                                selectedCat?.name ?? '',
                              ),
                        icon: const Icon(Icons.folder_open_rounded, size: 18),
                        label: Text(
                          csvState.isUploading
                              ? 'Uploading to Backend...'
                              : 'Browse & Upload .CSV File',
                        ),
                      ),
                    ],
                  ),
                ),
                if (csvState.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      csvState.errorMessage!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Or Quick-Paste Comma-Separated Numbers',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Useful for quick calling tests without building a separate spreadsheet.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _numbersCtrl,
                  maxLines: 3,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Mobile Numbers (comma or newline separated)',
                    hintText: '9876543210, +919876543211, 9123456789',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      '$detectedCount unique number(s) detected',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: detectedCount > 0
                            ? AppColors.success
                            : AppColors.textMuted,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: csvState.isUploading || detectedCount == 0
                          ? null
                          : () => _uploadPastedNumbers(
                              context,
                              validCategoryId,
                              selectedCat?.name ?? '',
                            ),
                      icon: const Icon(Icons.upload_rounded, size: 18),
                      label: const Text('Upload Pasted Numbers'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
