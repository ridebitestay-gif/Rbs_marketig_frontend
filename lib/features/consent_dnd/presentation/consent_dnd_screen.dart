import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';

class ConsentDndScreen extends ConsumerStatefulWidget {
  const ConsentDndScreen({super.key});

  @override
  ConsumerState<ConsentDndScreen> createState() => _ConsentDndScreenState();
}

class _ConsentDndScreenState extends ConsumerState<ConsentDndScreen> {
  final _scrubCtrl = TextEditingController();
  String? _scrubResult;

  @override
  void dispose() {
    _scrubCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suppression = ref.watch(suppressionProvider);
    final contacts = ref.watch(contactsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Consent & DND / Suppression Management',
          subtitle:
              'Maintain customer opt-in records, TRAI preference scrubbing, and Do-Not-Call suppression list.',
          actions: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () => _openAddSuppressionDialog(context),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('Add to Suppression List'),
            ),
          ],
        ),

        // Instant Number Scrub Check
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
                        hintText: 'Enter +91 mobile (e.g. +919422077889)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final num = _scrubCtrl.text.trim();
                      if (num.isEmpty) return;
                      final blocked = suppression.any((s) => s.mobile == num);
                      final contact = contacts
                          .where((c) => c.mobile == num)
                          .firstOrNull;
                      setState(() {
                        if (blocked) {
                          _scrubResult =
                              'BLOCKED: $num is in the Suppression / DND List. Automated calling prohibited.';
                        } else if (contact != null &&
                            contact.isEligibleForCalling) {
                          _scrubResult =
                              'ELIGIBLE: $num (${contact.businessName}) has verified consent proof (${contact.consentProof}).';
                        } else {
                          _scrubResult =
                              'INELIGIBLE: $num has no verified opt-in consent proof on record.';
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
        const SizedBox(height: 16),

        ResponsivePaginatedCollection<SuppressionEntryModel>(
          items: suppression,
          columns: const [
            DataColumn(label: Text('Mobile Number')),
            DataColumn(label: Text('Contact')),
            DataColumn(label: Text('Reason')),
            DataColumn(label: Text('Source')),
            DataColumn(label: Text('Added At')),
            DataColumn(label: Text('Action')),
          ],
          rowBuilder: (s) => DataRow(
            cells: [
              DataCell(
                Text(
                  s.mobile,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              DataCell(Text(s.contactName)),
              DataCell(StatusBadge(label: s.reason, color: AppColors.danger)),
              DataCell(Text(s.source)),
              DataCell(Text(s.addedAt)),
              DataCell(
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Remove from Suppression List',
                      message:
                          'Remove ${s.mobile} from DND suppression? Only do this with fresh written opt-in.',
                      confirmLabel: 'Remove',
                      isDanger: true,
                    );
                    if (ok && context.mounted) {
                      ref.read(suppressionProvider.notifier).removeEntry(s.id);
                      showAppSnackBar(context, 'Removed from suppression list');
                    }
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Remove'),
                ),
              ),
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
                      s.mobile,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    StatusBadge(label: s.reason, color: AppColors.danger),
                  ],
                ),
                const SizedBox(height: 4),
                Text(s.contactName),
                Text(
                  '${s.source} • ${s.addedAt}',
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

  Future<void> _openAddSuppressionDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final mobileCtrl = TextEditingController(text: '+91');
    final nameCtrl = TextEditingController();
    final reasonCtrl = TextEditingController(text: 'Manual Opt-Out Request');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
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
                    labelText: 'Mobile Number *',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 10) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Contact Name'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'Reason *'),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              ref
                  .read(suppressionProvider.notifier)
                  .addEntry(
                    SuppressionEntryModel(
                      id: 'sup_${DateTime.now().millisecondsSinceEpoch}',
                      mobile: mobileCtrl.text.trim(),
                      contactName: nameCtrl.text.trim().isEmpty
                          ? 'Manual Block'
                          : nameCtrl.text.trim(),
                      reason: reasonCtrl.text.trim(),
                      source: 'Admin Manual Block',
                      addedAt: '2026-12-07',
                    ),
                  );
              Navigator.of(ctx).pop();
              showAppSnackBar(
                context,
                'Added ${mobileCtrl.text.trim()} to DND suppression list',
              );
            },
            child: const Text('Suppress Number'),
          ),
        ],
      ),
    );
  }
}
