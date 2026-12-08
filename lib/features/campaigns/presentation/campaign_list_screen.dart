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

class CampaignListScreen extends ConsumerStatefulWidget {
  const CampaignListScreen({super.key});

  @override
  ConsumerState<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends ConsumerState<CampaignListScreen> {
  String _search = '';
  CampaignStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final campaigns = ref.watch(campaignsProvider);
    final filtered = campaigns.where((c) {
      final matchSearch =
          _search.isEmpty ||
          c.name.toLowerCase().contains(_search.toLowerCase()) ||
          c.categoryName.toLowerCase().contains(_search.toLowerCase());
      final matchStatus = _statusFilter == null || c.status == _statusFilter;
      return matchSearch && matchStatus;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Campaign Management',
          subtitle:
              'Create, validate, schedule, pause, and monitor outbound calling campaigns.',
          actions: [
            ElevatedButton.icon(
              onPressed: () => context.go('/campaigns/create'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create Campaign'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 270,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search campaigns...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 210,
                child: DropdownButtonFormField<CampaignStatus?>(
                  initialValue: _statusFilter,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Statuses'),
                    ),
                    for (final s in CampaignStatus.values)
                      DropdownMenuItem(
                        value: s,
                        child: Text(s.name.toUpperCase()),
                      ),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          EmptyStateWidget(
            icon: Icons.campaign_outlined,
            title: 'No campaigns found',
            message:
                'Create a new calling campaign using the multi-step wizard.',
            actionLabel: 'Create Campaign',
            onAction: () => context.go('/campaigns/create'),
          )
        else
          for (final c in filtered) ...[
            SaasCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${c.categoryName} • ${c.contactListLabel} • ${c.voiceTitle}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (c.complianceApproved)
                            const StatusBadge(
                              label: 'COMPLIANCE VERIFIED',
                              color: AppColors.success,
                              icon: Icons.verified_outlined,
                            ),
                          StatusBadge(
                            label: c.status.name.toUpperCase(),
                            color: statusColor(c.status),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: [
                      _MetricPill('Eligible', '${c.eligibleContacts}'),
                      _MetricPill('Completed', '${c.completedCalls}'),
                      _MetricPill('Answered', '${c.answeredCalls}'),
                      _MetricPill('Interested', '${c.interestedLeads}'),
                      _MetricPill('Window', '${c.startTime} – ${c.endTime}'),
                      _MetricPill(
                        'Concurrency',
                        '${c.maxConcurrentCalls} calls',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: c.progress,
                      minHeight: 8,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation(statusColor(c.status)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => context.go('/campaigns/${c.id}'),
                        icon: const Icon(Icons.visibility_outlined, size: 17),
                        label: const Text('Details'),
                      ),
                      if (c.status == CampaignStatus.running)
                        OutlinedButton.icon(
                          onPressed: () {
                            ref
                                .read(campaignsProvider.notifier)
                                .updateStatus(c.id, CampaignStatus.paused);
                            showAppSnackBar(context, '${c.name} paused');
                          },
                          icon: const Icon(Icons.pause_rounded, size: 17),
                          label: const Text('Pause'),
                        ),
                      if (c.status == CampaignStatus.paused ||
                          c.status == CampaignStatus.scheduled ||
                          c.status == CampaignStatus.approved ||
                          c.status == CampaignStatus.draft)
                        OutlinedButton.icon(
                          onPressed: () {
                            ref
                                .read(campaignsProvider.notifier)
                                .updateStatus(c.id, CampaignStatus.running);
                            showAppSnackBar(
                              context,
                              '${c.name} started in Mock Queue',
                            );
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 17),
                          label: Text(
                            c.status == CampaignStatus.paused
                                ? 'Resume'
                                : 'Start',
                          ),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Delete Campaign',
                            message:
                                'Delete campaign "${c.name}" from demo workspace?',
                            confirmLabel: 'Delete',
                            isDanger: true,
                          );
                          if (ok && context.mounted) {
                            ref
                                .read(campaignsProvider.notifier)
                                .deleteCampaign(c.id);
                            showAppSnackBar(context, 'Campaign deleted');
                          }
                        },
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
