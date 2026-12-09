import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../cubit/voice_library_cubit.dart';

class VoiceLibraryScreen extends StatefulWidget {
  const VoiceLibraryScreen({super.key});

  @override
  State<VoiceLibraryScreen> createState() => _VoiceLibraryScreenState();
}

class _VoiceLibraryScreenState extends State<VoiceLibraryScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final voices = context.watch<VoiceLibraryCubit>().state.items;
    final categories = context.watch<CategoriesCubit>().state.items;
    final filtered = voices
        .where(
          (v) =>
              v.title.toLowerCase().contains(_search.toLowerCase()) ||
              v.fileName.toLowerCase().contains(_search.toLowerCase()) ||
              v.categoryName.toLowerCase().contains(_search.toLowerCase()),
        )
        .toList();

    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Voice Library',
          subtitle:
              'Manage Marathi & regional IVR recordings (GET / POST /voice-assets multipart audio).',
          actions: [
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<VoiceLibraryCubit>().loadVoiceAssets(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Sync API'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openUploadDialog(context, categories),
              icon: const Icon(Icons.audio_file_outlined, size: 18),
              label: const Text('Upload Recording'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search Marathi recordings by title or category...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          EmptyStateWidget(
            icon: Icons.graphic_eq_rounded,
            title: 'No voice recordings found',
            message:
                'Upload a Marathi MP3/WAV prompt for your calling campaigns.',
            actionLabel: 'Upload Recording',
            onAction: () => _openUploadDialog(context, categories),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 14.0;
              final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final v in filtered)
                    SizedBox(
                      width: w,
                      child: SaasCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.purpleLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.graphic_eq_rounded,
                                    color: AppColors.purple,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        '${v.fileName} • ${v.version} • ${v.durationSeconds}s',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: v.isApproved ? 'APPROVED' : 'DRAFT',
                                  color: v.isApproved
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Chip(label: Text(v.language)),
                                Chip(label: Text(v.categoryName)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                v.transcript.isEmpty ? v.fileUrl : v.transcript,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      context.push('/voice-preview/${v.id}'),
                                  icon: const Icon(
                                    Icons.play_circle_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Preview Audio'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    context
                                        .read<VoiceLibraryCubit>()
                                        .toggleApproval(v.id);
                                    showAppSnackBar(
                                      context,
                                      'Approval toggled for ${v.title}',
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.verified_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    v.isApproved ? 'Revoke' : 'Approve',
                                  ),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                  ),
                                  onPressed: () async {
                                    final ok = await showConfirmDialog(
                                      context,
                                      title: 'Delete Voice Asset',
                                      message:
                                          'Delete "${v.title}" (${v.fileName})?',
                                      confirmLabel: 'Delete',
                                      isDanger: true,
                                    );
                                    if (ok && context.mounted) {
                                      context
                                          .read<VoiceLibraryCubit>()
                                          .deleteVoiceAsset(v.id);
                                      showAppSnackBar(
                                        context,
                                        'Voice recording deleted',
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 16,
                                  ),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Future<void> _openUploadDialog(
    BuildContext context,
    List<CategoryModel> categories,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final fileCtrl = TextEditingController(text: 'new_campaign_prompt_mr.mp3');
    final versionCtrl = TextEditingController(text: 'v1.0');
    final transcriptCtrl = TextEditingController();
    var categoryName = categories.isNotEmpty
        ? categories.first.name
        : 'Hospitals';
    var language = 'mr-IN';
    Uint8List? pickedBytes;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Upload Voice Recording'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 500),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final picked = await FilePicker.pickFile(
                            type: FileType.custom,
                            allowedExtensions: ['mp3', 'wav', 'm4a', 'ogg'],
                          );
                          if (picked != null) {
                            final bytes = await picked.readAsBytes();
                            setDialogState(() {
                              fileCtrl.text = picked.name;
                              pickedBytes = bytes;
                            });
                          }
                        } catch (_) {}
                      },
                      icon: const Icon(Icons.folder_open_rounded, size: 18),
                      label: const Text('Pick Audio (.mp3 / .wav / .m4a)'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Recording Title *',
                        hintText: 'e.g., Pharmacy Partner Welcome',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: fileCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Audio File Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: categoryName,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: [
                              for (final c in categories)
                                DropdownMenuItem(
                                  value: c.name,
                                  child: Text(c.name),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setDialogState(() => categoryName = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: versionCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Version',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: language,
                      decoration: const InputDecoration(labelText: 'Language'),
                      items: const [
                        DropdownMenuItem(
                          value: 'mr-IN',
                          child: Text('Marathi (mr-IN)'),
                        ),
                        DropdownMenuItem(
                          value: 'hi-IN',
                          child: Text('Hindi (hi-IN)'),
                        ),
                        DropdownMenuItem(
                          value: 'en-IN',
                          child: Text('English (en-IN)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => language = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: transcriptCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Marathi / Prompt Transcript *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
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
                if (!(formKey.currentState?.validate() ?? false)) return;
                final uploader = context.read<AuthCubit>().state.userName;
                await context.read<VoiceLibraryCubit>().uploadVoiceAsset(
                  bytes: pickedBytes,
                  fileName: fileCtrl.text.trim(),
                  title: titleCtrl.text.trim(),
                  language: language,
                  categoryName: categoryName,
                  durationSeconds: 36,
                  version: versionCtrl.text.trim(),
                  uploadedBy: uploader,
                  transcript: transcriptCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    'Uploaded "${titleCtrl.text.trim()}" to Voice Library',
                  );
                }
              },
              child: const Text('Save Recording'),
            ),
          ],
        ),
      ),
    );
  }
}
