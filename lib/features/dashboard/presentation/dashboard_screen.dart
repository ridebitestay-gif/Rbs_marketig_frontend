import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/admin_shell.dart';
import '../../../core/widgets/custom_charts.dart';
import '../../../core/widgets/saas_card.dart';
import '../../../utils/api_constants.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../../live_monitoring/cubit/calling_monitor_cubit.dart';
import '../cubit/dashboard_cubit.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<DashboardCubit>().checkHealth();
      context.read<CampaignsCubit>().loadCampaigns();
      context.read<ContactsCubit>().loadContacts();
      context.read<CallingMonitorCubit>()
        ..loadCalls()
        ..loadResponses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashState = context.watch<DashboardCubit>().state;
    final campaigns = context.watch<CampaignsCubit>().state.items;
    final contactsState = context.watch<ContactsCubit>().state;
    final monitorState = context.watch<CallingMonitorCubit>().state;
    final calls = monitorState.calls;
    final responses = monitorState.responses.isNotEmpty
        ? monitorState.responses
        : calls;

    final totalCalls = campaigns.fold<int>(0, (s, c) => s + c.completedCalls);
    final answeredCalls = campaigns.fold<int>(0, (s, c) => s + c.answeredCalls);
    final interestedLeads = campaigns.fold<int>(
      0,
      (s, c) => s + c.interestedLeads,
    );
    final failedCalls = campaigns.fold<int>(0, (s, c) => s + c.failedCalls);
    final totalCost = campaigns.fold<double>(
      0,
      (s, c) => s + c.estimatedCostInr,
    );

    // Dynamic Bar Chart grouped by live campaigns' categories
    final Map<String, ChartBarDatum> categoryChartMap = {};
    for (final c in campaigns) {
      final prev = categoryChartMap[c.categoryName];
      categoryChartMap[c.categoryName] = ChartBarDatum(
        label: c.categoryName,
        total: (prev?.total ?? 0) + c.completedCalls.toDouble(),
        answered: (prev?.answered ?? 0) + c.answeredCalls.toDouble(),
        interested: (prev?.interested ?? 0) + c.interestedLeads.toDouble(),
      );
    }
    final barData = categoryChartMap.values.toList();

    // Dynamic Donut segments from live call/response records
    final interestedCount = responses
        .where((r) => r.leadStatus == LeadStatus.interested)
        .length;
    final notInterestedCount = responses
        .where((r) => r.leadStatus == LeadStatus.notInterested)
        .length;
    final optOutCount = responses
        .where((r) => r.leadStatus == LeadStatus.optOut)
        .length;
    final noInputCount = responses
        .where(
          (r) =>
              r.leadStatus == LeadStatus.none ||
              r.leadStatus == LeadStatus.noResponse,
        )
        .length;

    final kpiCols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 4,
    );
    final moduleCols = Responsive.gridColumns(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 6,
    );
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Dashboard Overview',
          subtitle:
              'Tap any module box below to manage RideBiteStay campaigns, contacts, IVR, SMS, WhatsApp, and compliance.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.push('/csv-import'),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Import CSV'),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/campaigns/create'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Campaign'),
            ),
          ],
        ),

        // Live Backend Health Strip
        SaasCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: dashState.health.isBackendReachable
              ? AppColors.successLight
              : AppColors.dangerLight,
          borderColor: dashState.health.isBackendReachable
              ? AppColors.success.withValues(alpha: 0.35)
              : AppColors.danger.withValues(alpha: 0.35),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    dashState.health.isBackendReachable
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    size: 20,
                    color: dashState.health.isBackendReachable
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      dashState.health.isBackendReachable
                          ? 'Backend Online: ${dashState.health.service} (${dashState.health.environment}) • DB: ${dashState.health.database} • Mode: ${dashState.health.providerMode}'
                          : 'API Unreachable (${ApiConstants.baseUrl}): ${dashState.errorMessage ?? "Check connection"}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: dashState.isLoading
                    ? null
                    : () => context.read<DashboardCubit>().checkHealth(),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  dashState.isLoading ? 'Checking...' : 'Check /health',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ALL SECTIONS AS CLICKABLE BOXES ON DASHBOARD
        const Text(
          'All Control Center Modules',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Quick-access boxes for every workflow section.',
          style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 12.0;
            final boxWidth =
                (constraints.maxWidth - spacing * (moduleCols - 1)) /
                moduleCols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in kModuleBoxes)
                  SizedBox(
                    width: boxWidth,
                    child: InkWell(
                      onTap: () => context.push(item.route),
                      borderRadius: BorderRadius.circular(14),
                      child: SaasCard(
                        padding: EdgeInsets.all(isMobile ? 12 : 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: item.accentColor.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 20,
                                    color: item.accentColor,
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 13,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),

        // KPI Grid
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (kpiCols - 1)) / kpiCols;
            final kpis = [
              KpiStatCard(
                title: 'Total Calls',
                value: '$totalCalls',
                subtitle:
                    '${contactsState.total} contacts • ₹${totalCost.toStringAsFixed(0)} est.',
                icon: Icons.call_made_rounded,
                accentColor: AppColors.primary,
                trendLabel: dashState.health.providerMode.toUpperCase(),
              ),
              KpiStatCard(
                title: 'Answered Calls',
                value: '$answeredCalls',
                subtitle: totalCalls == 0
                    ? '0% pickup rate'
                    : '${((answeredCalls / totalCalls) * 100).toStringAsFixed(1)}% pickup rate',
                icon: Icons.phone_in_talk_rounded,
                accentColor: AppColors.info,
              ),
              KpiStatCard(
                title: 'Interested Leads',
                value: '$interestedLeads',
                subtitle: 'Press 1 DTMF responses ready for follow-up',
                icon: Icons.thumb_up_alt_rounded,
                accentColor: AppColors.success,
              ),
              KpiStatCard(
                title: 'Failed / Unreachable',
                value: '$failedCalls',
                subtitle: 'Tracked across campaign attempts',
                icon: Icons.call_missed_outgoing_rounded,
                accentColor: AppColors.danger,
              ),
            ];
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final kpi in kpis) SizedBox(width: cardWidth, child: kpi),
              ],
            );
          },
        ),
        const SizedBox(height: 18),

        // Dynamic Charts Section
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 900;
            final barCard = SaasCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Campaign Volume & Conversion',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/reports'),
                        child: const Text('View Reports'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (barData.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No campaign metrics available yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  else
                    ResponsiveBarChart(data: barData),
                ],
              ),
            );

            final donutCard = SaasCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'IVR DTMF Response Split',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Live distribution from GET /calling/responses',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  ResponsiveDonutChart(
                    centerValue: '$interestedCount',
                    centerLabel: 'Interested',
                    segments: [
                      DonutSegment(
                        label: 'Press 1 • Interested',
                        value: interestedCount.toDouble(),
                        color: AppColors.success,
                      ),
                      DonutSegment(
                        label: 'Press 2 • Not Interested',
                        value: notInterestedCount.toDouble(),
                        color: AppColors.warning,
                      ),
                      DonutSegment(
                        label: 'Press 9 • Opt-Out',
                        value: optOutCount.toDouble(),
                        color: AppColors.danger,
                      ),
                      DonutSegment(
                        label: 'No Input / Pending',
                        value: noInputCount.toDouble(),
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ],
              ),
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: barCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: donutCard),
                ],
              );
            }
            return Column(
              children: [barCard, const SizedBox(height: 16), donutCard],
            );
          },
        ),
        const SizedBox(height: 18),

        // Active Campaigns & Recent Events
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 950;
            final campaignsCard = SaasCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Campaigns',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/campaigns'),
                        child: const Text('All Campaigns'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (campaigns.isEmpty)
                    const Text(
                      'No campaigns created yet.',
                      style: TextStyle(color: AppColors.textMuted),
                    )
                  else
                    for (final c in campaigns.take(4)) ...[
                      InkWell(
                        onTap: () => context.push('/campaigns/${c.id}'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Text(
                                    c.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: c.status.apiValue.toUpperCase(),
                                    color: statusColor(c.status),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${c.categoryName} • ${c.completedCalls}/${c.eligibleContacts} calls • ${c.interestedLeads} leads',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: c.progress,
                                  minHeight: 7,
                                  backgroundColor: AppColors.border,
                                  valueColor: AlwaysStoppedAnimation(
                                    statusColor(c.status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                ],
              ),
            );

            final recentCard = SaasCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Recent Call & IVR Events',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/live-monitor'),
                        child: const Text('Live Monitor'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (calls.isEmpty)
                    const Text(
                      'No call attempts recorded yet.',
                      style: TextStyle(color: AppColors.textMuted),
                    )
                  else
                    for (final call in calls.take(5))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: AppColors.primaryLight,
                              child: Text(
                                call.dtmfInput == '-' ? '?' : call.dtmfInput,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    call.organizationName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${call.contactName} • ${call.mobileNumber}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isMobile) const SizedBox(width: 8),
                            StatusBadge(
                              label: call.status.apiValue.toUpperCase(),
                              color: call.status == CallAttemptStatus.completed
                                  ? AppColors.success
                                  : call.status == CallAttemptStatus.failed
                                  ? AppColors.danger
                                  : AppColors.info,
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: campaignsCard),
                  const SizedBox(width: 16),
                  Expanded(child: recentCard),
                ],
              );
            }
            return Column(
              children: [campaignsCard, const SizedBox(height: 16), recentCard],
            );
          },
        ),
      ],
    );
  }
}
