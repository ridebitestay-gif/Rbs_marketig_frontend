import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../live_monitoring/cubit/calling_monitor_cubit.dart';

class ResponseManagementScreen extends StatefulWidget {
  const ResponseManagementScreen({super.key});

  @override
  State<ResponseManagementScreen> createState() =>
      _ResponseManagementScreenState();
}

class _ResponseManagementScreenState extends State<ResponseManagementScreen> {
  LeadStatus? _filter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CallingMonitorCubit>().loadResponses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final monitorState = context.watch<CallingMonitorCubit>().state;
    final responses = monitorState.responses;
    final filtered = responses.where((c) {
      return _filter == null || c.leadStatus == _filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Response Management',
          subtitle:
              'Track lead_status (interested, not_interested, callback, opt_out, no_response) via GET /calling/responses.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context
                  .read<CallingMonitorCubit>()
                  .loadResponses(leadStatus: _filter?.apiValue),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('All (${responses.length})'),
                selected: _filter == null,
                onSelected: (_) {
                  setState(() => _filter = null);
                  context.read<CallingMonitorCubit>().loadResponses();
                },
              ),
              for (final r in LeadStatus.values)
                ChoiceChip(
                  label: Text(r.apiValue),
                  selected: _filter == r,
                  onSelected: (_) {
                    setState(() => _filter = r);
                    context.read<CallingMonitorCubit>().loadResponses(
                      leadStatus: r.apiValue,
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (monitorState.isLoading)
          const LoadingStateWidget(message: 'Loading IVR responses...')
        else if (monitorState.errorMessage != null && responses.isEmpty)
          ErrorStateWidget(
            message: monitorState.errorMessage!,
            onRetry: () => context.read<CallingMonitorCubit>().loadResponses(),
          )
        else
          ResponsivePaginatedCollection<CallRecordModel>(
            items: filtered,
            rowsPerPage: 6,
            columns: const [
              DataColumn(label: Text('Partner & Contact')),
              DataColumn(label: Text('Campaign')),
              DataColumn(label: Text('IVR Lead Status')),
              DataColumn(label: Text('Timestamp')),
            ],
            rowBuilder: (c) => DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.organizationName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${c.contactName} • ${c.mobileNumber}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(Text(c.campaignName)),
                DataCell(_responseBadge(c.leadStatus, c.dtmfInput)),
                DataCell(Text(c.timestamp)),
              ],
            ),
            mobileCardBuilder: (c) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Text(
                        c.organizationName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      _responseBadge(c.leadStatus, c.dtmfInput),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${c.contactName} • ${c.mobileNumber}'),
                  Text(
                    '${c.campaignName} • ${c.timestamp}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _responseBadge(LeadStatus r, String digit) {
    final (color, label) = switch (r) {
      LeadStatus.interested => (AppColors.success, 'Press $digit • interested'),
      LeadStatus.notInterested => (
        AppColors.warning,
        'Press $digit • not_interested',
      ),
      LeadStatus.callback => (AppColors.info, 'Press $digit • callback'),
      LeadStatus.optOut => (AppColors.danger, 'Press $digit • opt_out'),
      LeadStatus.noResponse => (AppColors.textMuted, 'no_response'),
      LeadStatus.none => (AppColors.textMuted, 'none'),
    };
    return StatusBadge(label: label, color: color);
  }
}
