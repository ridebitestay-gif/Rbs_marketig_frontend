import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';

class AudioPreviewScreen extends ConsumerStatefulWidget {
  const AudioPreviewScreen({super.key, required this.voiceId});

  final String voiceId;

  @override
  ConsumerState<AudioPreviewScreen> createState() => _AudioPreviewScreenState();
}

class _AudioPreviewScreenState extends ConsumerState<AudioPreviewScreen> {
  bool _playing = false;
  double _positionSeconds = 0;
  double _speed = 1.0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay(int totalSeconds) {
    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      setState(() {
        _positionSeconds += 0.25 * _speed;
        if (_positionSeconds >= totalSeconds) {
          _positionSeconds = 0;
          _playing = false;
          _timer?.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final voices = ref.watch(voiceLibraryProvider);
    final voice = voices.where((v) => v.id == widget.voiceId).firstOrNull;

    if (voice == null) {
      return EmptyStateWidget(
        icon: Icons.audio_file_outlined,
        title: 'Voice recording not found',
        message: 'Return to Voice Library to select an audio asset.',
        actionLabel: 'Back to Voice Library',
        onAction: () => context.go('/voice-library'),
      );
    }

    final total = voice.durationSeconds.toDouble();
    final progress = total == 0
        ? 0.0
        : (_positionSeconds / total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Audio Recording Preview',
          subtitle: '${voice.title} (${voice.fileName})',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/voice-library'),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back to Voice Library'),
            ),
          ],
        ),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voice.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${voice.language} • ${voice.categoryName} • Version ${voice.version}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  StatusBadge(
                    label: voice.isApproved ? 'APPROVED FOR IVR' : 'DRAFT',
                    color: voice.isApproved
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Simulated Waveform Player
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.sidebarBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 70,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const barCount = 44;
                          final barW = (constraints.maxWidth / barCount).clamp(
                            3.0,
                            14.0,
                          );
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              for (var i = 0; i < barCount; i++)
                                Builder(
                                  builder: (_) {
                                    final ratio = i / barCount;
                                    final active = ratio <= progress;
                                    final h =
                                        16 +
                                        ((math.sin(i * 0.7) + 1) * 22) +
                                        (i % 3) * 4;
                                    return Container(
                                      width: (barW * 0.55).clamp(2.5, 7.0),
                                      height: h.clamp(12.0, 64.0),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? const Color(0xFF60A5FA)
                                            : const Color(0xFF334155),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Slider(
                      value: _positionSeconds.clamp(0, total),
                      min: 0,
                      max: total,
                      activeColor: const Color(0xFF60A5FA),
                      inactiveColor: const Color(0xFF334155),
                      onChanged: (v) => setState(() => _positionSeconds = v),
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.primary,
                              ),
                              onPressed: () =>
                                  _togglePlay(voice.durationSeconds),
                              icon: Icon(
                                _playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                _timer?.cancel();
                                setState(() {
                                  _playing = false;
                                  _positionSeconds = 0;
                                });
                              },
                              icon: const Icon(
                                Icons.stop_rounded,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_positionSeconds.toStringAsFixed(0)}s / ${voice.durationSeconds}s',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final spd in [0.75, 1.0, 1.25])
                              ChoiceChip(
                                label: Text('${spd}x'),
                                selected: _speed == spd,
                                onSelected: (_) => setState(() => _speed = spd),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Voice Script / Transcript',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  voice.transcript,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Uploaded by ${voice.uploadedBy} on ${voice.uploadedAt} • Simulated playback preview (no external audio CDN connected)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
