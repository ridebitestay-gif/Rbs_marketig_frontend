import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../staff_roles/cubit/staff_roles_cubit.dart';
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
  Widget build(BuildContext context) {
    final calls = context.watch<CallingMonitorCubit>().state.calls;
    final auth = context.watch<AuthCubit>().state;
    final permissions = context.watch<StaffRolesCubit>().state.permissions;
    final canAccessRecordings =
        auth.role == StaffRole.superAdmin ||
        (permissions[auth.role]?['recordings:access'] ?? false);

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
              'Complete audit log of call attempts (GET /calling/calls), durations, and DTMF inputs.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<CallingMonitorCubit>().loadCalls(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Sync API'),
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
        ResponsivePaginatedCollection<CallRecordModel>(
          items: filtered,
          rowsPerPage: 6,
          columns: const [
            DataColumn(label: Text('Contact & Organization')),
            DataColumn(label: Text('Campaign')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('DTMF')),
            DataColumn(label: Text('Duration')),
            DataColumn(label: Text('Recording')),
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
              DataCell(
                OutlinedButton.icon(
                  onPressed: () {
                    if (!canAccessRecordings) {
                      showAppSnackBar(
                        context,
                        'Restricted by RBAC: Role "${auth.role.apiValue}" cannot access recordings.',
                        isError: true,
                      );
                      return;
                    }
                    _showRecordingModal(context, call);
                  },
                  icon: Icon(
                    canAccessRecordings
                        ? Icons.play_circle_outline
                        : Icons.lock_outline,
                    size: 16,
                  ),
                  label: Text(canAccessRecordings ? 'Play' : 'Restricted'),
                ),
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
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    if (!canAccessRecordings) {
                      showAppSnackBar(
                        context,
                        'Restricted by RBAC policy',
                        isError: true,
                      );
                      return;
                    }
                    _showRecordingModal(context, call);
                  },
                  icon: Icon(
                    canAccessRecordings
                        ? Icons.play_circle_outline
                        : Icons.lock_outline,
                    size: 16,
                  ),
                  label: Text(
                    canAccessRecordings
                        ? 'Preview Call Recording'
                        : 'RBAC Restricted',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showRecordingModal(BuildContext context, CallRecordModel call) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Call Recording • ${call.providerCallId}'),
        content: SizedBox(
          width: Responsive.dialogWidth(ctx, maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${call.organizationName} (${call.contactName})'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.sidebarBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.graphic_eq, color: Color(0xFF60A5FA)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Simulated Cloud Storage Stream (${call.durationSeconds}s)\nRecording disclosure verified.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
