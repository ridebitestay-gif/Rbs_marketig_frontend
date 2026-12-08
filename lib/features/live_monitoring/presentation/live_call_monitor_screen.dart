import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';

class LiveCallMonitorScreen extends ConsumerWidget {
  const LiveCallMonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callsProvider);
    final campaigns = ref.watch(campaignsProvider);

    final queued = calls.where((c) => c.state == CallState.queued).length;
    final ringing = calls.where((c) => c.state == CallState.ringing).length;
    final answered = calls.where((c) => c.state == CallState.answered).length;
    final failed = calls.where((c) => c.state == CallState.failed).length;
    final cols = Responsive.gridColumns(
      context,
      mobile: 2,
      tablet: 2,
      desktop: 4,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Live Call Monitor',
          subtitle:
              'Real-time visibility into BullMQ calling worker slots: Queued, Ringing, Answered, and Failed.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/call-history'),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('Call History'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(callsProvider.notifier).simulateLiveTick();
                showAppSnackBar(
                  context,
                  'Simulated one Mock Worker queue progression tick',
                );
              },
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('Simulate Worker Tick'),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final cards = [
              KpiStatCard(
                title: 'Queued',
                value: '$queued',
                subtitle: 'Waiting in Redis BullMQ',
                icon: Icons.hourglass_bottom_rounded,
                accentColor: AppColors.purple,
              ),
              KpiStatCard(
                title: 'Ringing',
                value: '$ringing',
                subtitle: 'Active dialing lines',
                icon: Icons.ring_volume_rounded,
                accentColor: AppColors.info,
              ),
              KpiStatCard(
                title: 'Answered',
                value: '$answered',
                subtitle: 'Playing Marathi IVR',
                icon: Icons.phone_in_talk_rounded,
                accentColor: AppColors.success,
              ),
              KpiStatCard(
                title: 'Failed',
                value: '$failed',
                subtitle: 'Eligible for retry queue',
                icon: Icons.call_end_rounded,
                accentColor: AppColors.danger,
              ),
            ];
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final card in cards) SizedBox(width: w, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Running Campaign Controls',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final c in campaigns.where(
                (c) =>
                    c.status == CampaignStatus.running ||
                    c.status == CampaignStatus.paused,
              ))
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Concurrency: ${c.maxConcurrentCalls} • ${c.completedCalls}/${c.eligibleContacts} completed',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          StatusBadge(
                            label: c.status.name.toUpperCase(),
                            color: statusColor(c.status),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              final next = c.status == CampaignStatus.running
                                  ? CampaignStatus.paused
                                  : CampaignStatus.running;
                              ref
                                  .read(campaignsProvider.notifier)
                                  .updateStatus(c.id, next);
                              showAppSnackBar(
                                context,
                                '${c.name} -> ${next.name}',
                              );
                            },
                            icon: Icon(
                              c.status == CampaignStatus.running
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 16,
                            ),
                            label: Text(
                              c.status == CampaignStatus.running
                                  ? 'Pause'
                                  : 'Resume',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Live Worker Stream',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final call in calls)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: Responsive.isMobile(context)
                            ? double.infinity
                            : 360,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${call.businessName} • ${call.contactName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${call.mobile} • ${call.campaignName}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              call.notes,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Chip(
                            label: Text(
                              'DTMF: ${call.dtmfInput}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          StatusBadge(
                            label: call.state.name.toUpperCase(),
                            color: _colorForState(call.state),
                          ),
                        ],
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

  Color _colorForState(CallState s) {
    switch (s) {
      case CallState.completed:
        return AppColors.success;
      case CallState.answered:
        return AppColors.primary;
      case CallState.ringing:
        return AppColors.info;
      case CallState.queued:
        return AppColors.purple;
      case CallState.failed:
      case CallState.noAnswer:
        return AppColors.danger;
    }
  }
}
