import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../system_settings/cubit/system_settings_cubit.dart';

class CallingSchedulerScreen extends StatefulWidget {
  const CallingSchedulerScreen({super.key});

  @override
  State<CallingSchedulerScreen> createState() => _CallingSchedulerScreenState();
}

class _CallingSchedulerScreenState extends State<CallingSchedulerScreen> {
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
    final campaigns = campaignsState.items;
    final settings = context.watch<SystemSettingsCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Calling Scheduler & Queue Limits',
          subtitle:
              'Inspect campaign calling windows, allowed days, concurrency limits, CPS, and retry intervals.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<CampaignsCubit>().loadCampaigns(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/campaigns/create'),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Schedule Campaign'),
            ),
          ],
        ),
        SaasCard(
          color: AppColors.primaryLight,
          borderColor: AppColors.primary.withValues(alpha: 0.25),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Global Default Calling Window (TRAI Compliance)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Text(
                    'Allowed Window: ${settings.defaultWindowStart} – ${settings.defaultWindowEnd} (${settings.defaultTimezone}) • Daily Cap: ${settings.dailyCallCap} calls',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const StatusBadge(
                label: 'BullMQ Rate Limiter',
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (campaignsState.isLoading)
          const LoadingStateWidget(message: 'Loading scheduled campaigns...')
        else if (campaigns.isEmpty)
          EmptyStateWidget(
            icon: Icons.schedule_rounded,
            title: 'No scheduled campaigns',
            message:
                'Create a campaign to configure calling windows and concurrency.',
            actionLabel: 'Create Campaign',
            onAction: () => context.push('/campaigns/create'),
          )
        else
          for (final c in campaigns) ...[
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
                          Text(
                            'Dates: ${c.startDate} to ${c.endDate} • Window: ${c.windowStartTime} – ${c.windowEndTime}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge(
                        label: c.status.apiValue.toUpperCase(),
                        color: statusColor(c.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text('Concurrent: ${c.maxConcurrentCalls}')),
                      Chip(label: Text('CPS: ${c.callsPerSecond}/s')),
                      Chip(label: Text('Max Retries: ${c.maxAttempts}')),
                      Chip(
                        label: Text('Retry Delay: ${c.retryIntervalMinutes}m'),
                      ),
                      Chip(
                        label: Text(
                          'Days: ${c.allowedDays.map((d) => d.toUpperCase()).join(", ")}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/campaigns/${c.id}'),
                      icon: const Icon(Icons.visibility_outlined, size: 17),
                      label: const Text('View Campaign Controls'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
