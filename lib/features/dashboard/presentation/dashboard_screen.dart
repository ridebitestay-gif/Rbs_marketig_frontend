import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_charts.dart';
import '../../../core/widgets/saas_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(campaignsProvider);
    final contacts = ref.watch(contactsProvider);
    final calls = ref.watch(callsProvider);
    final categories = ref.watch(categoriesProvider);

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

    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 4,
    );
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Dashboard Overview',
          subtitle:
              'Real-time summary of RideBiteStay campaigns, IVR responses, and compliance readiness.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go('/csv-import'),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Import CSV'),
            ),
            ElevatedButton.icon(
              onPressed: () => context.go('/campaigns/create'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Campaign'),
            ),
          ],
        ),

        // KPI Grid using LayoutBuilder so items NEVER overflow or overlap
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final kpis = [
              KpiStatCard(
                title: 'Total Calls',
                value: '$totalCalls',
                subtitle:
                    '${contacts.length} active demo contacts • ₹${totalCost.toStringAsFixed(0)} est.',
                icon: Icons.call_made_rounded,
                accentColor: AppColors.primary,
                trendLabel: 'Mock Queue',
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
                trendLabel: 'Hot Leads',
              ),
              KpiStatCard(
                title: 'Failed / Unreachable',
                value: '$failedCalls',
                subtitle: 'Auto-scheduled within retry policy limits',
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

        // Charts Section (Responsive 2-col on Desktop, Stacked on Mobile)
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
                        onPressed: () => context.go('/reports'),
                        child: const Text('View Reports'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const ResponsiveBarChart(
                    data: [
                      ChartBarDatum(
                        label: 'Hospitals',
                        total: 540,
                        answered: 392,
                        interested: 94,
                      ),
                      ChartBarDatum(
                        label: 'Hotels',
                        total: 410,
                        answered: 295,
                        interested: 78,
                      ),
                      ChartBarDatum(
                        label: 'Restaurants',
                        total: 275,
                        answered: 190,
                        interested: 48,
                      ),
                      ChartBarDatum(
                        label: 'Drivers',
                        total: 510,
                        answered: 388,
                        interested: 132,
                      ),
                    ],
                  ),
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
                    'Press 1 (Interested) • Press 2 (No) • Press 9 (Opt-Out)',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  ResponsiveDonutChart(
                    centerValue: '$interestedLeads',
                    centerLabel: 'Interested',
                    segments: [
                      DonutSegment(
                        label: 'Press 1 • Interested',
                        value: interestedLeads.toDouble(),
                        color: AppColors.success,
                      ),
                      const DonutSegment(
                        label: 'Press 2 • Not Interested',
                        value: 118,
                        color: AppColors.warning,
                      ),
                      const DonutSegment(
                        label: 'Press 9 • Opt-Out',
                        value: 24,
                        color: AppColors.danger,
                      ),
                      const DonutSegment(
                        label: 'No Input',
                        value: 66,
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

        // Active Campaigns & Recent IVR Responses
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
                          'Active & Scheduled Campaigns',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/campaigns'),
                        child: const Text('All Campaigns'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final c in campaigns.take(4)) ...[
                    InkWell(
                      onTap: () => context.go('/campaigns/${c.id}'),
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
                                  label: c.status.name.toUpperCase(),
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
                        onPressed: () => context.go('/live-monitor'),
                        child: const Text('Live Monitor'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                                  call.businessName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${call.contactName} • ${call.mobile}',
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
                            label: call.state.name.toUpperCase(),
                            color: call.state == CallState.completed
                                ? AppColors.success
                                : call.state == CallState.failed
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
        const SizedBox(height: 18),

        // Quick Category Breakdown Strip
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Partner Categories Summary',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final cat in categories)
                    InkWell(
                      onTap: () => context.go('/categories'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: isMobile ? double.infinity : 230,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconForCategory(cat.iconName),
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${cat.contactCount} contacts',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconForCategory(String name) {
    switch (name) {
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      default:
        return Icons.directions_car_rounded;
    }
  }
}
