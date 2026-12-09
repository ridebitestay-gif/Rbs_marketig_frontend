import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../live_monitoring/cubit/calling_monitor_cubit.dart';
import '../cubit/campaigns_cubit.dart';

class CampaignDetailsScreen extends StatefulWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  Map<String, dynamic>? _analytics;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      final data = await context.read<CampaignsCubit>().fetchAnalytics(
        widget.campaignId,
      );
      if (mounted && data != null) {
        setState(() => _analytics = data);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final campaigns = context.watch<CampaignsCubit>().state.items;
    final calls = context
        .watch<CallingMonitorCubit>()
        .state
        .calls
        .where((c) => c.campaignId == widget.campaignId)
        .toList();

    final campaign = campaigns
        .where((c) => c.id == widget.campaignId)
        .firstOrNull;

    if (campaign == null) {
      return EmptyStateWidget(
        icon: Icons.campaign_outlined,
        title: 'Campaign not found',
        message: 'The selected campaign may have been deleted.',
        actionLabel: 'Back to Campaigns',
        onAction: () => context.pop(),
      );
    }

    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 4,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: campaign.name,
          subtitle:
              '${campaign.categoryName} • ${campaign.ivrFlowName} • ${campaign.startDate} to ${campaign.endDate} (${campaign.windowStartTime} – ${campaign.windowEndTime})',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Back'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final msg = await context
                    .read<CampaignsCubit>()
                    .validateCampaign(campaign.id);
                if (context.mounted) showAppSnackBar(context, msg);
              },
              icon: const Icon(Icons.fact_check_outlined, size: 17),
              label: const Text('Validate'),
            ),
            if (campaign.status == CampaignStatus.running)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                ),
                onPressed: () async {
                  await context.read<CampaignsCubit>().pauseCampaign(
                    campaign.id,
                  );
                  if (context.mounted) {
                    showAppSnackBar(context, 'Campaign paused');
                  }
                },
                icon: const Icon(Icons.pause_rounded, size: 18),
                label: const Text('Pause Campaign'),
              )
            else if (campaign.status == CampaignStatus.paused)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                onPressed: () async {
                  await context.read<CampaignsCubit>().resumeCampaign(
                    campaign.id,
                  );
                  if (context.mounted) {
                    showAppSnackBar(context, 'Campaign resumed');
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Resume Campaign'),
              )
            else if (campaign.status != CampaignStatus.completed)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                onPressed: () async {
                  await context.read<CampaignsCubit>().startCampaign(
                    campaign.id,
                  );
                  if (context.mounted) {
                    showAppSnackBar(context, 'Campaign started');
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Start Campaign'),
              ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final totalRec =
                _analytics?['totalRecipients'] ?? campaign.eligibleContacts;
            final totalAtt =
                _analytics?['totalAttempts'] ?? campaign.completedCalls;
            final interested =
                _analytics?['interestedCount'] ?? campaign.interestedLeads;
            final optOut = _analytics?['optOutCount'] ?? 0;

            final cards = [
              KpiStatCard(
                title: 'Eligible Recipients',
                value: '$totalRec',
                subtitle: 'Out of ${campaign.totalContacts} total uploaded',
                icon: Icons.people_outline,
                accentColor: AppColors.primary,
              ),
              KpiStatCard(
                title: 'Total Attempts',
                value: '$totalAtt',
                subtitle:
                    '${(campaign.progress * 100).toStringAsFixed(0)}% queue completed',
                icon: Icons.phone_forwarded_rounded,
                accentColor: AppColors.info,
              ),
              KpiStatCard(
                title: 'Interested Leads',
                value: '$interested',
                subtitle: 'Press 1 DTMF responses',
                icon: Icons.thumb_up_alt_outlined,
                accentColor: AppColors.success,
              ),
              KpiStatCard(
                title: 'Failed / Opt-Out',
                value: '${campaign.failedCalls} / $optOut',
                subtitle: 'Max attempts: ${campaign.maxAttempts}',
                icon: Icons.error_outline,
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
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    'Configuration & Compliance Summary',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      StatusBadge(
                        label:
                            'COMPLIANCE: ${campaign.complianceStatus.apiValue.toUpperCase()}',
                        color: campaign.complianceApproved
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      StatusBadge(
                        label: campaign.status.apiValue.toUpperCase(),
                        color: statusColor(campaign.status),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 24,
                runSpacing: 10,
                children: [
                  _DetailKv('Contact List', campaign.contactListLabel),
                  _DetailKv('Voice Asset', campaign.voiceTitle),
                  _DetailKv('IVR Flow', campaign.ivrFlowName),
                  _DetailKv(
                    'Max Concurrent / CPS',
                    '${campaign.maxConcurrentCalls} / ${campaign.callsPerSecond} cps',
                  ),
                  _DetailKv(
                    'Retry Interval',
                    '${campaign.retryIntervalMinutes} mins',
                  ),
                  _DetailKv('Allowed Days', campaign.allowedDays.join(', ')),
                  _DetailKv(
                    'Estimated Cost',
                    '₹${campaign.estimatedCostInr.toStringAsFixed(2)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent Campaign Call Attempts',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/call-history'),
                    child: const Text('Full Call History'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (calls.isEmpty)
                const Text(
                  'No call attempts recorded yet for this campaign.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                for (final call in calls)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        call.dtmfInput == '-' ? '?' : call.dtmfInput,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    title: Text(
                      '${call.organizationName} (${call.contactName})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${call.mobileNumber} • ${call.notes}'),
                    trailing: StatusBadge(
                      label: call.status.apiValue.toUpperCase(),
                      color: call.status == CallAttemptStatus.completed
                          ? AppColors.success
                          : AppColors.info,
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailKv extends StatelessWidget {
  const _DetailKv(this.k, this.v);

  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            k,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            v,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
