import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/saas_card.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../system_settings/cubit/system_settings_cubit.dart';

class CallingSchedulerScreen extends StatelessWidget {
  const CallingSchedulerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final campaigns = context.watch<CampaignsCubit>().state.items;
    final settings = context.watch<SystemSettingsCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Calling Scheduler & Queue Limits',
          subtitle:
              'Configure campaign calling windows, allowed days, concurrency limits, CPS, and retry intervals.',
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
                label: 'BullMQ Rate Limiter Active',
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
                  child: ElevatedButton.icon(
                    onPressed: () => _openEditScheduleDialog(context, c),
                    icon: const Icon(Icons.edit_calendar_outlined, size: 17),
                    label: const Text('Edit Schedule & Limits'),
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

  Future<void> _openEditScheduleDialog(
    BuildContext context,
    CampaignModel c,
  ) async {
    var startDate = c.startDate;
    var endDate = c.endDate;
    var start = c.windowStartTime;
    var end = c.windowEndTime;
    var concurrent = c.maxConcurrentCalls;
    var cps = c.callsPerSecond;
    var attempts = c.maxAttempts;
    var retryMin = c.retryIntervalMinutes;
    final days = Set<String>.from(c.allowedDays);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Schedule: ${c.name}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 490),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime(2026, 12, 10),
                            firstDate: DateTime(2026, 1, 1),
                            lastDate: DateTime(2028, 12, 31),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              startDate =
                                  '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month, size: 16),
                        label: Text('Start: $startDate'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime(2026, 12, 20),
                            firstDate: DateTime(2026, 1, 1),
                            lastDate: DateTime(2028, 12, 31),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              endDate =
                                  '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                        icon: const Icon(Icons.event, size: 16),
                        label: Text('End: $endDate'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: const TimeOfDay(hour: 10, minute: 0),
                          );
                          if (t != null) {
                            setDialogState(() {
                              start =
                                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
                            });
                          }
                        },
                        icon: const Icon(Icons.schedule, size: 16),
                        label: Text('From: $start'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: const TimeOfDay(hour: 17, minute: 0),
                          );
                          if (t != null) {
                            setDialogState(() {
                              end =
                                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
                            });
                          }
                        },
                        icon: const Icon(Icons.schedule, size: 16),
                        label: Text('To: $end'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Allowed Calling Days',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final d in [
                        'mon',
                        'tue',
                        'wed',
                        'thu',
                        'fri',
                        'sat',
                        'sun',
                      ])
                        FilterChip(
                          label: Text(d.toUpperCase()),
                          selected: days.contains(d),
                          onSelected: (sel) => setDialogState(() {
                            if (sel) {
                              days.add(d);
                            } else {
                              days.remove(d);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Max Concurrent Calls: $concurrent (CPS: $cps)'),
                  Slider(
                    value: concurrent.toDouble(),
                    min: 1,
                    max: 20,
                    divisions: 19,
                    onChanged: (v) =>
                        setDialogState(() => concurrent = v.round()),
                  ),
                  Text('Max Retry Attempts: $attempts'),
                  Slider(
                    value: attempts.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (v) =>
                        setDialogState(() => attempts = v.round()),
                  ),
                  Text('Retry Delay: $retryMin minutes'),
                  Slider(
                    value: retryMin.toDouble(),
                    min: 15,
                    max: 120,
                    divisions: 7,
                    onChanged: (v) =>
                        setDialogState(() => retryMin = v.round()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<CampaignsCubit>().updateSchedule(
                  id: c.id,
                  startDate: startDate,
                  endDate: endDate,
                  windowStartTime: start,
                  windowEndTime: end,
                  maxConcurrentCalls: concurrent,
                  callsPerSecond: cps,
                  maxAttempts: attempts,
                  retryIntervalMinutes: retryMin,
                  allowedDays: days.toList(),
                );
                Navigator.of(ctx).pop();
                showAppSnackBar(context, 'Updated schedule for ${c.name}');
              },
              child: const Text('Save Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}
