import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../contacts/cubit/contacts_cubit.dart';
import '../cubit/consent_dnd_cubit.dart';

class ConsentDndScreen extends StatefulWidget {
  const ConsentDndScreen({super.key});

  @override
  State<ConsentDndScreen> createState() => _ConsentDndScreenState();
}

class _ConsentDndScreenState extends State<ConsentDndScreen> {
  final _scrubCtrl = TextEditingController();
  String? _scrubResult;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ConsentDndCubit>().loadAll();
      context.read<ContactsCubit>().loadContacts();
    });
  }

  @override
  void dispose() {
    _scrubCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cdState = context.watch<ConsentDndCubit>().state;
    final suppression = cdState.suppressions;
    final consents = cdState.consents;
    final contacts = context.watch<ContactsCubit>().state.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Consent & DND / Suppression Management',
          subtitle:
              'Manage consent records (GET/POST /consents) and suppression list (GET/POST /suppression).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<ConsentDndCubit>().loadAll(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () => _openAddSuppressionDialog(context),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('Add Suppression'),
            ),
          ],
        ),
        SaasCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pre-Call Compliance & DND Scrub Checker',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: Responsive.isMobile(context) ? double.infinity : 280,
                    child: TextField(
                      controller: _scrubCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Enter +91 mobile number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final num = _scrubCtrl.text.trim();
                      if (num.isEmpty) return;
                      final blocked = suppression.any(
                        (s) => s.mobileNumber == num,
                      );
                      final contact = contacts
                          .where((c) => c.mobileNumber == num)
                          .firstOrNull;
                      setState(() {
                        if (blocked) {
                          _scrubResult =
                              'BLOCKED: $num is in the Suppression / DND List.';
                        } else if (contact != null &&
                            contact.isEligibleForCalling) {
                          _scrubResult =
                              'ELIGIBLE: $num (${contact.organizationName}) has approved consent.';
                        } else {
                          _scrubResult =
                              'INELIGIBLE: $num has no verified opt-in consent record.';
                        }
                      });
                    },
                    icon: const Icon(Icons.verified_user_outlined, size: 18),
                    label: const Text('Run Scrub Check'),
                  ),
                ],
              ),
              if (_scrubResult != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _scrubResult!.startsWith('ELIGIBLE')
                        ? AppColors.successLight
                        : AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _scrubResult!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _scrubResult!.startsWith('ELIGIBLE')
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SaasCard(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('Suppression List (${suppression.length})'),
                selected: _tabIndex == 0,
                onSelected: (_) => setState(() => _tabIndex = 0),
              ),
              ChoiceChip(
                label: Text('Consent Records (${consents.length})'),
                selected: _tabIndex == 1,
                onSelected: (_) => setState(() => _tabIndex = 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (cdState.isLoading)
          const LoadingStateWidget(message: 'Loading compliance records...')
        else if (cdState.errorMessage != null &&
            suppression.isEmpty &&
            consents.isEmpty)
          ErrorStateWidget(
            message: cdState.errorMessage!,
            onRetry: () => context.read<ConsentDndCubit>().loadAll(),
          )
        else if (_tabIndex == 0)
          ResponsivePaginatedCollection<SuppressionEntryModel>(
            items: suppression,
            columns: const [
              DataColumn(label: Text('Mobile Number')),
              DataColumn(label: Text('Channel')),
              DataColumn(label: Text('Reason')),
              DataColumn(label: Text('Source')),
              DataColumn(label: Text('Added At')),
            ],
            rowBuilder: (s) => DataRow(
              cells: [
                DataCell(
                  Text(
                    s.mobileNumber,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataCell(Text(s.channel.apiValue)),
                DataCell(
                  StatusBadge(
                    label: s.reason.apiValue,
                    color: AppColors.danger,
                  ),
                ),
                DataCell(Text(s.source)),
                DataCell(Text(s.addedAt)),
              ],
            ),
            mobileCardBuilder: (s) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(
                        s.mobileNumber,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      StatusBadge(
                        label: s.reason.apiValue,
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Channel: ${s.channel.apiValue} • ${s.source}'),
                  Text(
                    s.addedAt,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ResponsivePaginatedCollection<ConsentRecordModel>(
            items: consents,
            columns: const [
              DataColumn(label: Text('Contact ID')),
              DataColumn(label: Text('Channel')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Source')),
              DataColumn(label: Text('Proof')),
            ],
            rowBuilder: (c) => DataRow(
              cells: [
                DataCell(Text('#${c.contactId}')),
                DataCell(Text(c.channel.apiValue)),
                DataCell(
                  StatusBadge(
                    label: c.status.apiValue,
                    color: c.status == ConsentStatus.approved
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
                DataCell(Text(c.source)),
                DataCell(Text(c.proofReference)),
              ],
            ),
            mobileCardBuilder: (c) => SaasCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact #${c.contactId} • ${c.channel.apiValue}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge(
                    label: c.status.apiValue,
                    color: c.status == ConsentStatus.approved
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                  const SizedBox(height: 4),
                  Text('${c.source} • ${c.proofReference}'),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openAddSuppressionDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final mobileCtrl = TextEditingController(text: '+91');
    final sourceCtrl = TextEditingController(text: 'admin_manual');
    var channel = SuppressionChannel.all;
    var reason = SuppressionReason.manualBlock;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Number to Suppression List'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 440),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: mobileCtrl,
                    decoration: const InputDecoration(
                      labelText: 'mobile_number *',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 10) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<SuppressionChannel>(
                    isExpanded: true,
                    initialValue: channel,
                    decoration: const InputDecoration(labelText: 'channel'),
                    items: [
                      for (final c in SuppressionChannel.values)
                        DropdownMenuItem(value: c, child: Text(c.apiValue)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => channel = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<SuppressionReason>(
                    isExpanded: true,
                    initialValue: reason,
                    decoration: const InputDecoration(labelText: 'reason'),
                    items: [
                      for (final r in SuppressionReason.values)
                        DropdownMenuItem(value: r, child: Text(r.apiValue)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => reason = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: sourceCtrl,
                    decoration: const InputDecoration(labelText: 'source'),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final err = await context
                    .read<ConsentDndCubit>()
                    .addSuppression(
                      mobileNumber: mobileCtrl.text.trim(),
                      channel: channel,
                      reason: reason,
                      source: sourceCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    err ??
                        'Added ${mobileCtrl.text.trim()} to suppression list',
                    isError: err != null,
                  );
                }
              },
              child: const Text('Suppress Number'),
            ),
          ],
        ),
      ),
    );
  }
}
