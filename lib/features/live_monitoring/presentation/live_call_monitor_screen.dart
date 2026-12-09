import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../../utils/api_constants.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../cubit/calling_monitor_cubit.dart';

class LiveCallMonitorScreen extends StatefulWidget {
  const LiveCallMonitorScreen({super.key});

  @override
  State<LiveCallMonitorScreen> createState() => _LiveCallMonitorScreenState();
}

class _LiveCallMonitorScreenState extends State<LiveCallMonitorScreen> {
  String _selectedCampaignId = '1';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<CallingMonitorCubit>()
        ..connectSocketAndJoin(campaignId: _selectedCampaignId)
        ..loadCalls(campaignId: _selectedCampaignId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final monitorState = context.watch<CallingMonitorCubit>().state;
    final calls = monitorState.calls;
    final campaigns = context.watch<CampaignsCubit>().state.items;

    final queued = calls
        .where((c) => c.status == CallAttemptStatus.queued)
        .length;
    final ringing = calls
        .where((c) => c.status == CallAttemptStatus.ringing)
        .length;
    final answered = calls
        .where((c) => c.status == CallAttemptStatus.answered)
        .length;
    final failed = calls
        .where((c) => c.status == CallAttemptStatus.failed)
        .length;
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
          title: 'Live Call Monitor (Socket.IO)',
          subtitle:
              'Real-time BullMQ call stream via Socket.IO (${ApiConstants.socketUrl} • join_campaign).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.push('/call-history'),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('Call History'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                context.read<CallingMonitorCubit>().simulateLiveTick();
                showAppSnackBar(
                  context,
                  'Simulated live call_status_update / live_call_event tick',
                );
              },
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('Simulate Worker Tick'),
            ),
          ],
        ),

        // Socket.IO Connection & Room Selector Strip
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(
                    label: monitorState.socketConnected
                        ? 'SOCKET.IO LIVE'
                        : 'SOCKET STANDBY (MOCK)',
                    color: monitorState.socketConnected
                        ? AppColors.success
                        : AppColors.warning,
                    icon: Icons.sensors,
                  ),
                  Text(
                    'Room: campaign_${monitorState.joinedCampaignId ?? _selectedCampaignId}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 290,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue:
                      campaigns.any((c) => c.id == _selectedCampaignId)
                      ? _selectedCampaignId
                      : (campaigns.isNotEmpty ? campaigns.first.id : '1'),
                  decoration: const InputDecoration(
                    labelText: 'Join Campaign Room',
                  ),
                  items: [
                    for (final c in campaigns)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedCampaignId = v);
                      context.read<CallingMonitorCubit>().connectSocketAndJoin(
                        campaignId: v,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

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

        if (monitorState.liveEvents.isNotEmpty) ...[
          SaasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Socket.IO Events (call_status_update / live_call_event)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                for (final ev in monitorState.liveEvents.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '• attemptId=${ev.attemptId} | eventType=${ev.eventType} | dtmfDigit=${ev.dtmfDigit ?? "-"}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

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
                            label: c.status.apiValue.toUpperCase(),
                            color: statusColor(c.status),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              if (c.status == CampaignStatus.running) {
                                await context
                                    .read<CampaignsCubit>()
                                    .pauseCampaign(c.id);
                              } else {
                                await context
                                    .read<CampaignsCubit>()
                                    .resumeCampaign(c.id);
                              }
                              if (context.mounted) {
                                showAppSnackBar(context, '${c.name} updated');
                              }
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
                              '${call.organizationName} • ${call.contactName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${call.mobileNumber} • ${call.campaignName}',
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
                            label: call.status.apiValue.toUpperCase(),
                            color: _colorForState(call.status),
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

  Color _colorForState(CallAttemptStatus s) {
    switch (s) {
      case CallAttemptStatus.completed:
        return AppColors.success;
      case CallAttemptStatus.answered:
        return AppColors.primary;
      case CallAttemptStatus.ringing:
      case CallAttemptStatus.initiated:
        return AppColors.info;
      case CallAttemptStatus.queued:
        return AppColors.purple;
      case CallAttemptStatus.failed:
      case CallAttemptStatus.busy:
      case CallAttemptStatus.noAnswer:
        return AppColors.danger;
    }
  }
}
