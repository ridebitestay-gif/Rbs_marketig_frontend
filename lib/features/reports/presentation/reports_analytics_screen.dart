import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/custom_charts.dart';
import '../../../core/widgets/saas_card.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../categories/cubit/categories_cubit.dart';

class ReportsAnalyticsScreen extends StatefulWidget {
  const ReportsAnalyticsScreen({super.key});

  @override
  State<ReportsAnalyticsScreen> createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends State<ReportsAnalyticsScreen> {
  String _period = 'Weekly';
  String _categoryFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final campaigns = context.watch<CampaignsCubit>().state.items;
    final categories = context.watch<CategoriesCubit>().state.items;

    final filtered = campaigns.where((c) {
      return _categoryFilter == 'ALL' || c.categoryName == _categoryFilter;
    }).toList();

    final multiplier = switch (_period) {
      'Daily' => 0.25,
      'Monthly' => 3.5,
      _ => 1.0,
    };

    final chartData = [
      for (final c in filtered)
        ChartBarDatum(
          label: c.categoryName,
          total: (c.completedCalls * multiplier).clamp(10, 5000),
          answered: (c.answeredCalls * multiplier).clamp(5, 5000),
          interested: (c.interestedLeads * multiplier).clamp(2, 5000),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Call Reports & Analytics',
          subtitle:
              'Daily, Weekly, and Monthly campaign performance with demo CSV export.',
          actions: [
            ElevatedButton.icon(
              onPressed: () => _showExportCsvDialog(context, filtered),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Export Demo CSV'),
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
              Wrap(
                spacing: 8,
                children: [
                  for (final p in ['Daily', 'Weekly', 'Monthly'])
                    ChoiceChip(
                      label: Text(p),
                      selected: _period == p,
                      onSelected: (_) => setState(() => _period = p),
                    ),
                ],
              ),
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 210,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _categoryFilter,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    const DropdownMenuItem(
                      value: 'ALL',
                      child: Text('All Categories'),
                    ),
                    for (final c in categories)
                      DropdownMenuItem(value: c.name, child: Text(c.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _categoryFilter = v);
                  },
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
              Text(
                '$_period Performance Overview',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (chartData.isEmpty)
                const Text(
                  'No campaign metrics for selected filter.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                ResponsiveBarChart(data: chartData, height: 240),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Campaign Summary Breakdown',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final c in filtered)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    c.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${c.categoryName} • ${c.completedCalls} completed • ${c.answeredCalls} answered • ${c.interestedLeads} leads',
                  ),
                  trailing: Text(
                    '₹${c.estimatedCostInr.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showExportCsvDialog(
    BuildContext context,
    List<CampaignModel> campaigns,
  ) {
    final buffer = StringBuffer(
      'Campaign,Category,Eligible,Completed,Answered,Interested,EstimatedCostINR\n',
    );
    for (final c in campaigns) {
      buffer.writeln(
        '"${c.name}","${c.categoryName}",${c.eligibleContacts},${c.completedCalls},${c.answeredCalls},${c.interestedLeads},${c.estimatedCostInr}',
      );
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Generated Demo CSV Report'),
        content: SizedBox(
          width: Responsive.dialogWidth(ctx, maxWidth: 560),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                buffer.toString(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              showAppSnackBar(context, 'Demo CSV export preview generated');
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
