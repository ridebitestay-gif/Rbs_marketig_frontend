import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../../utils/audio_duration_reader.dart';
import '../cubit/voice_library_cubit.dart';

class VoiceLibraryScreen extends StatefulWidget {
  const VoiceLibraryScreen({super.key});

  @override
  State<VoiceLibraryScreen> createState() => _VoiceLibraryScreenState();
}

class _VoiceLibraryScreenState extends State<VoiceLibraryScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<VoiceLibraryCubit>().loadVoiceAssets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = context.watch<VoiceLibraryCubit>().state;
    final filtered = voiceState.items
        .where(
          (v) =>
              v.title.toLowerCase().contains(_search.toLowerCase()) ||
              v.fileName.toLowerCase().contains(_search.toLowerCase()) ||
              v.language.toLowerCase().contains(_search.toLowerCase()),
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
              'Manage regional IVR recordings (GET / POST /voice-assets multipart audio).',
          actions: [
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<VoiceLibraryCubit>().loadVoiceAssets(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openUploadDialog(context),
              icon: const Icon(Icons.audio_file_outlined, size: 18),
              label: const Text('Upload Recording'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search recordings by title, file name, or language...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        const SizedBox(height: 16),
        if (voiceState.isLoading)
          const LoadingStateWidget(message: 'Loading voice assets...')
        else if (voiceState.errorMessage != null && voiceState.items.isEmpty)
          ErrorStateWidget(
            message: voiceState.errorMessage!,
            onRetry: () => context.read<VoiceLibraryCubit>().loadVoiceAssets(),
          )
        else if (filtered.isEmpty)
          EmptyStateWidget(
            icon: Icons.graphic_eq_rounded,
            title: 'No voice recordings found',
            message: 'Upload an MP3/WAV/M4A/OGG recording for your campaigns.',
            actionLabel: 'Upload Recording',
            onAction: () => _openUploadDialog(context),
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
                                        '${v.fileName} • ${v.durationSeconds}s',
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
                                if (v.uploadedAt.isNotEmpty)
                                  Chip(label: Text(v.uploadedAt)),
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
                                v.fileUrl,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  context.push('/voice-preview/${v.id}'),
                              icon: const Icon(
                                Icons.play_circle_outline,
                                size: 18,
                              ),
                              label: const Text('Preview Details'),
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

  Future<void> _openUploadDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    var language = 'mr-IN';
    String? pickedFileName;
    Uint8List? pickedBytes;
    var uploading = false;
    var detectingDuration = false;
    int? detectedSeconds;
    String? dialogError;

    String formatDuration(int sec) {
      final m = (sec ~/ 60).toString();
      final s = (sec % 60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    Future<void> pickAudio(
      BuildContext ctx,
      void Function(void Function()) setDialogState, {
      required bool anyFile,
    }) async {
      try {
        final picked = await FilePicker.pickFile(
          type: anyFile ? FileType.any : FileType.custom,
          allowedExtensions: anyFile
              ? null
              : ['mp3', 'wav', 'm4a', 'mp4', 'ogg', 'aac', 'mpeg', 'webm'],
        );
        if (picked != null) {
          final bytes = await picked.readAsBytes();
          if (titleCtrl.text.trim().isEmpty) {
            final dotIdx = picked.name.lastIndexOf('.');
            titleCtrl.text = dotIdx > 0
                ? picked.name.substring(0, dotIdx)
                : picked.name;
          }
          setDialogState(() {
            pickedFileName = picked.name;
            pickedBytes = bytes;
            detectingDuration = true;
            detectedSeconds = null;
            durationCtrl.text = '';
            dialogError = null;
          });
          final sec = await AudioDurationReader.readDurationSeconds(
            bytes,
            picked.name,
          );
          if (!ctx.mounted) return;
          setDialogState(() {
            detectingDuration = false;
            detectedSeconds = sec;
            if (sec != null && sec > 0) {
              durationCtrl.text = '$sec';
            }
          });
        }
      } catch (e) {
        if (!ctx.mounted) return;
        setDialogState(() {
          detectingDuration = false;
          dialogError = 'Audio file selection failed: $e';
        });
      }
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Upload Voice Recording (POST /voice-assets)'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 500),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: uploading
                          ? null
                          : () =>
                                pickAudio(ctx, setDialogState, anyFile: false),
                      icon: const Icon(Icons.folder_open_rounded, size: 18),
                      label: Text(
                        pickedFileName != null
                            ? '$pickedFileName (${(pickedBytes!.length / 1024).toStringAsFixed(0)} KB)'
                            : 'Select Audio (.mp3 / .wav / .m4a / .mp4 / .ogg) *',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: uploading
                            ? null
                            : () =>
                                  pickAudio(ctx, setDialogState, anyFile: true),
                        child: const Text(
                          'File not visible? Browse All Files (*.*)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Recording Title *',
                        hintText: 'e.g., Hospital Intro Marathi',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: language,
                            decoration: const InputDecoration(
                              labelText: 'language',
                            ),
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
                              if (v != null) {
                                setDialogState(() => language = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: durationCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: detectingDuration
                                  ? 'Detecting...'
                                  : 'Duration (s)',
                              hintText: 'Auto',
                            ),
                            validator: (v) {
                              final raw = (v ?? '').trim();
                              if (raw.isEmpty) return 'Required';
                              final parsed = int.tryParse(raw);
                              if (parsed == null || parsed <= 0) {
                                return 'Enter valid seconds';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    if (pickedFileName != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          detectingDuration
                              ? 'Reading exact audio length...'
                              : detectedSeconds != null
                              ? 'Auto-detected length: ${detectedSeconds}s (${formatDuration(detectedSeconds!)})'
                              : 'Could not auto-read length from this file — enter duration in seconds.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: detectedSeconds != null
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                    if (dialogError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: uploading ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: uploading
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      if (pickedBytes == null || pickedFileName == null) {
                        setDialogState(
                          () =>
                              dialogError = 'Please select an audio file first',
                        );
                        return;
                      }
                      setDialogState(() {
                        uploading = true;
                        dialogError = null;
                      });
                      final err = await context
                          .read<VoiceLibraryCubit>()
                          .uploadVoiceAsset(
                            bytes: pickedBytes!,
                            fileName: pickedFileName!,
                            title: titleCtrl.text.trim(),
                            language: language,
                            durationSeconds: int.tryParse(
                              durationCtrl.text.trim(),
                            ),
                          );
                      if (err != null) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            uploading = false;
                            dialogError = err;
                          });
                        }
                        return;
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (context.mounted) {
                        showAppSnackBar(
                          context,
                          'Uploaded "${titleCtrl.text.trim()}"',
                        );
                      }
                    },
              child: Text(uploading ? 'Uploading...' : 'Upload Audio'),
            ),
          ],
        ),
      ),
    );
  }
}
