import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/calling_monitor_cubit.dart';

class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  String _search = '';
  CallAttemptStatus? _stateFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CallingMonitorCubit>().loadCalls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final monitorState = context.watch<CallingMonitorCubit>().state;
    final calls = monitorState.calls;

    final filtered = calls.where((c) {
      final matchSearch =
          _search.isEmpty ||
          c.organizationName.toLowerCase().contains(_search.toLowerCase()) ||
          c.contactName.toLowerCase().contains(_search.toLowerCase()) ||
          c.mobileNumber.contains(_search) ||
          c.providerCallId.toLowerCase().contains(_search.toLowerCase());
      final matchState = _stateFilter == null || c.status == _stateFilter;
      return matchSearch && matchState;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Call History',
          subtitle:
              'Complete log of outbound attempts (GET /calling/calls), durations, and DTMF inputs.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<CallingMonitorCubit>().loadCalls(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 270,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search organization, phone, Call ID...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 200,
                child: DropdownButtonFormField<CallAttemptStatus?>(
                  isExpanded: true,
                  initialValue: _stateFilter,
                  decoration: const InputDecoration(labelText: 'Call Status'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Statuses'),
                    ),
                    for (final s in CallAttemptStatus.values)
                      DropdownMenuItem(
                        value: s,
                        child: Text(s.apiValue.toUpperCase()),
                      ),
                  ],
                  onChanged: (v) => setState(() => _stateFilter = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (monitorState.isLoading)
          const LoadingStateWidget(message: 'Loading call history...')
        else if (monitorState.errorMessage != null && calls.isEmpty)
          ErrorStateWidget(
            message: monitorState.errorMessage!,
            onRetry: () => context.read<CallingMonitorCubit>().loadCalls(),
          )
        else
          ResponsivePaginatedCollection<CallRecordModel>(
            items: filtered,
            rowsPerPage: 6,
            columns: const [
              DataColumn(label: Text('Contact & Organization')),
              DataColumn(label: Text('Campaign')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('DTMF')),
              DataColumn(label: Text('Duration')),
            ],
            rowBuilder: (call) => DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        call.organizationName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${call.contactName} • ${call.mobileNumber}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(call.campaignName),
                      Text(
                        '${call.providerCallId} • ${call.timestamp}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  StatusBadge(
                    label: call.status.apiValue.toUpperCase(),
                    color: call.status == CallAttemptStatus.completed
                        ? AppColors.success
                        : call.status == CallAttemptStatus.failed
                        ? AppColors.danger
                        : AppColors.info,
                  ),
                ),
                DataCell(Text('Press ${call.dtmfInput}')),
                DataCell(
                  Text('${call.durationSeconds}s (Try #${call.attemptNumber})'),
                ),
              ],
            ),
            mobileCardBuilder: (call) => SaasCard(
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
                        call.organizationName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      StatusBadge(
                        label: call.status.apiValue.toUpperCase(),
                        color: call.status == CallAttemptStatus.completed
                            ? AppColors.success
                            : AppColors.info,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${call.contactName} • ${call.mobileNumber}'),
                  Text(
                    '${call.campaignName} • DTMF ${call.dtmfInput} • ${call.durationSeconds}s',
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
}
