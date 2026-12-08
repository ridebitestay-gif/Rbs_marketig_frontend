import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';

class CampaignDetailsScreen extends ConsumerWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(campaignsProvider);
    final calls = ref
        .watch(callsProvider)
        .where((c) => c.campaignId == campaignId)
        .toList();

    final campaign = campaigns.where((c) => c.id == campaignId).firstOrNull;

    if (campaign == null) {
      return EmptyStateWidget(
        icon: Icons.campaign_outlined,
        title: 'Campaign not found',
        message: 'The selected campaign may have been deleted.',
        actionLabel: 'Back to Campaigns',
        onAction: () => context.go('/campaigns'),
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
              '${campaign.categoryName} • ${campaign.ivrFlowName} • ${campaign.scheduleDate} (${campaign.startTime} – ${campaign.endTime})',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/campaigns'),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('All Campaigns'),
            ),
            if (campaign.status == CampaignStatus.running)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                ),
                onPressed: () {
                  ref
                      .read(campaignsProvider.notifier)
                      .updateStatus(campaign.id, CampaignStatus.paused);
                  showAppSnackBar(context, 'Campaign paused');
                },
                icon: const Icon(Icons.pause_rounded, size: 18),
                label: const Text('Pause Campaign'),
              )
            else if (campaign.status != CampaignStatus.completed)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                onPressed: () {
                  ref
                      .read(campaignsProvider.notifier)
                      .updateStatus(campaign.id, CampaignStatus.running);
                  showAppSnackBar(context, 'Campaign running in Mock Queue');
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(
                  campaign.status == CampaignStatus.paused
                      ? 'Resume Campaign'
                      : 'Start Campaign',
                ),
              ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final cards = [
              KpiStatCard(
                title: 'Eligible Contacts',
                value: '${campaign.eligibleContacts}',
                subtitle: 'Out of ${campaign.totalContacts} total uploaded',
                icon: Icons.people_outline,
                accentColor: AppColors.primary,
              ),
              KpiStatCard(
                title: 'Completed Calls',
                value: '${campaign.completedCalls}',
                subtitle:
                    '${(campaign.progress * 100).toStringAsFixed(0)}% queue completed',
                icon: Icons.phone_forwarded_rounded,
                accentColor: AppColors.info,
              ),
              KpiStatCard(
                title: 'Interested Leads',
                value: '${campaign.interestedLeads}',
                subtitle: 'Press 1 DTMF responses',
                icon: Icons.thumb_up_alt_outlined,
                accentColor: AppColors.success,
              ),
              KpiStatCard(
                title: 'Failed Calls',
                value: '${campaign.failedCalls}',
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
                  StatusBadge(
                    label: campaign.status.name.toUpperCase(),
                    color: statusColor(campaign.status),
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
                    'Max Concurrent Calls',
                    '${campaign.maxConcurrentCalls}',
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
                    onPressed: () => context.go('/call-history'),
                    child: const Text('Full Call History'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (calls.isEmpty)
                const Text(
                  'No mock call attempts recorded yet for this campaign.',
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
                      '${call.businessName} (${call.contactName})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${call.mobile} • ${call.notes}'),
                    trailing: StatusBadge(
                      label: call.state.name.toUpperCase(),
                      color: call.state == CallState.completed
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
