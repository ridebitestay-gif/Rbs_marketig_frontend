import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/campaigns_cubit.dart';

class CampaignListScreen extends StatefulWidget {
  const CampaignListScreen({super.key});

  @override
  State<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends State<CampaignListScreen> {
  String _search = '';
  CampaignStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CampaignsCubit>().loadCampaigns();
    });
  }

  @override
  Widget build(BuildContext context) {
    final campaignsState = context.watch<CampaignsCubit>().state;
    final filtered = campaignsState.items.where((c) {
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
              'Create, validate, start, pause, and resume outbound calling campaigns (GET / POST /campaigns).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<CampaignsCubit>().loadCampaigns(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/campaigns/create'),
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
                  isExpanded: true,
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
                        child: Text(s.apiValue.toUpperCase()),
                      ),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (campaignsState.isLoading)
          const LoadingStateWidget(message: 'Loading campaigns...')
        else if (campaignsState.errorMessage != null &&
            campaignsState.items.isEmpty)
          ErrorStateWidget(
            message: campaignsState.errorMessage!,
            onRetry: () => context.read<CampaignsCubit>().loadCampaigns(),
          )
        else if (filtered.isEmpty)
          EmptyStateWidget(
            icon: Icons.campaign_outlined,
            title: 'No campaigns found',
            message: 'Create a new calling campaign using the wizard.',
            actionLabel: 'Create Campaign',
            onAction: () => context.push('/campaigns/create'),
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
                            '${c.categoryName} • ${c.voiceTitle} • ${c.ivrFlowName}',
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
                          StatusBadge(
                            label:
                                'COMPLIANCE: ${c.complianceStatus.apiValue.toUpperCase()}',
                            color: c.complianceApproved
                                ? AppColors.success
                                : AppColors.warning,
                            icon: Icons.verified_outlined,
                          ),
                          StatusBadge(
                            label: c.status.apiValue.toUpperCase(),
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
                      _MetricPill(
                        'Window',
                        '${c.windowStartTime} – ${c.windowEndTime}',
                      ),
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
                        onPressed: () => context.push('/campaigns/${c.id}'),
                        icon: const Icon(Icons.visibility_outlined, size: 17),
                        label: const Text('Details'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final (valid, msg) = await context
                              .read<CampaignsCubit>()
                              .validateCampaign(c.id);
                          if (context.mounted) {
                            showAppSnackBar(context, msg, isError: !valid);
                          }
                        },
                        icon: const Icon(Icons.fact_check_outlined, size: 17),
                        label: const Text('Validate'),
                      ),
                      if (c.status == CampaignStatus.running ||
                          c.status == CampaignStatus.queued)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final err = await context
                                .read<CampaignsCubit>()
                                .pauseCampaign(c.id);
                            if (context.mounted) {
                              showAppSnackBar(
                                context,
                                err ?? '${c.name} paused',
                                isError: err != null,
                              );
                            }
                          },
                          icon: const Icon(Icons.pause_rounded, size: 17),
                          label: const Text('Pause'),
                        ),
                      if (c.status == CampaignStatus.paused)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final err = await context
                                .read<CampaignsCubit>()
                                .resumeCampaign(c.id);
                            if (context.mounted) {
                              showAppSnackBar(
                                context,
                                err ?? '${c.name} resumed',
                                isError: err != null,
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 17),
                          label: const Text('Resume'),
                        ),
                      if (c.status == CampaignStatus.scheduled ||
                          c.status == CampaignStatus.approved ||
                          c.status == CampaignStatus.draft)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final cubit = context.read<CampaignsCubit>();
                            if (!c.complianceApproved) {
                              final (valid, msg) = await cubit.validateCampaign(
                                c.id,
                              );
                              if (!context.mounted) return;
                              if (!valid) {
                                showAppSnackBar(context, msg, isError: true);
                                return;
                              }
                            }
                            final err = await cubit.startCampaign(c.id);
                            if (context.mounted) {
                              showAppSnackBar(
                                context,
                                err ?? '${c.name} started',
                                isError: err != null,
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 17),
                          label: Text(
                            c.complianceApproved ? 'Start' : 'Validate & Start',
                          ),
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
