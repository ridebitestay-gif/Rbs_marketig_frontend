import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../cubit/contacts_cubit.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  String _search = '';
  String _categoryFilter = 'ALL';
  String _eligibilityFilter = 'ALL';
  bool _sortAsc = true;

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<ContactsCubit>().state.items;
    final categories = context.watch<CategoriesCubit>().state.items;

    var filtered = contacts.where((c) {
      final matchesSearch =
          _search.isEmpty ||
          c.organizationName.toLowerCase().contains(_search.toLowerCase()) ||
          c.contactPerson.toLowerCase().contains(_search.toLowerCase()) ||
          c.mobileNumber.contains(_search) ||
          c.city.toLowerCase().contains(_search.toLowerCase());
      final matchesCategory =
          _categoryFilter == 'ALL' || c.categoryName == _categoryFilter;
      final matchesEligibility = switch (_eligibilityFilter) {
        'ELIGIBLE' => c.isEligibleForCalling,
        'PENDING' => c.consentStatus == ConsentStatus.pending,
        'BLOCKED' =>
          c.isDnd || c.isSuppressed || c.consentStatus == ConsentStatus.revoked,
        _ => true,
      };
      return matchesSearch && matchesCategory && matchesEligibility;
    }).toList();

    filtered.sort(
      (a, b) => _sortAsc
          ? a.organizationName.compareTo(b.organizationName)
          : b.organizationName.compareTo(a.organizationName),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Contact Management',
          subtitle:
              'Search, verify consent proofs, and manage partner contacts (GET / POST /contacts).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<ContactsCubit>().loadContacts(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Sync API'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/csv-import'),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('CSV Import Wizard'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openContactDialog(context, categories),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Add Contact'),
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
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 270,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search organization, mobile, city...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 190,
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
              SizedBox(
                width: Responsive.isMobile(context) ? double.infinity : 190,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _eligibilityFilter,
                  decoration: const InputDecoration(
                    labelText: 'Calling Status',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('All Statuses')),
                    DropdownMenuItem(
                      value: 'ELIGIBLE',
                      child: Text('Calling Eligible'),
                    ),
                    DropdownMenuItem(
                      value: 'PENDING',
                      child: Text('Consent Pending'),
                    ),
                    DropdownMenuItem(
                      value: 'BLOCKED',
                      child: Text('DND / Revoked'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _eligibilityFilter = v);
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => _sortAsc = !_sortAsc),
                icon: Icon(
                  _sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                ),
                label: Text(_sortAsc ? 'Name A–Z' : 'Name Z–A'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsivePaginatedCollection<ContactModel>(
          items: filtered,
          rowsPerPage: 6,
          emptyTitle: 'No contacts match filters',
          emptyMessage:
              'Adjust your filters or import verified contacts via CSV.',
          columns: const [
            DataColumn(label: Text('Organization')),
            DataColumn(label: Text('Contact Person')),
            DataColumn(label: Text('Mobile')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Consent & DND')),
            DataColumn(label: Text('Actions')),
          ],
          rowBuilder: (contact) => DataRow(
            cells: [
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.organizationName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${contact.city} • ${contact.source}',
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
                    Text(contact.contactPerson),
                    Text(
                      contact.contactType,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(contact.mobileNumber)),
              DataCell(
                StatusBadge(
                  label: contact.categoryName,
                  color: AppColors.indigo,
                ),
              ),
              DataCell(_consentBadge(contact)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit Contact',
                      icon: const Icon(Icons.edit_outlined, size: 19),
                      onPressed: () => _openContactDialog(
                        context,
                        categories,
                        existing: contact,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete Contact',
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: AppColors.danger,
                      ),
                      onPressed: () => _deleteContact(context, contact),
                    ),
                  ],
                ),
              ),
            ],
          ),
          mobileCardBuilder: (contact) => SaasCard(
            padding: const EdgeInsets.all(14),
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
                      contact.organizationName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    _consentBadge(contact),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${contact.contactPerson} (${contact.contactType})',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  '${contact.mobileNumber} • ${contact.city} • ${contact.categoryName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _openContactDialog(
                        context,
                        categories,
                        existing: contact,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                      onPressed: () => _deleteContact(context, contact),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _consentBadge(ContactModel c) {
    if (c.isDnd || c.isSuppressed) {
      return const StatusBadge(
        label: 'DND / OPT-OUT',
        color: AppColors.danger,
        icon: Icons.block,
      );
    }
    switch (c.consentStatus) {
      case ConsentStatus.approved:
        return const StatusBadge(
          label: 'APPROVED',
          color: AppColors.success,
          icon: Icons.verified_outlined,
        );
      case ConsentStatus.pending:
        return const StatusBadge(
          label: 'PENDING',
          color: AppColors.warning,
          icon: Icons.hourglass_top_rounded,
        );
      case ConsentStatus.revoked:
        return const StatusBadge(label: 'REVOKED', color: AppColors.danger);
    }
  }

  Future<void> _deleteContact(
    BuildContext context,
    ContactModel contact,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Contact',
      message: 'Remove ${contact.organizationName} (${contact.mobileNumber})?',
      confirmLabel: 'Delete',
      isDanger: true,
    );
    if (ok && context.mounted) {
      context.read<ContactsCubit>().deleteContact(contact.id);
      showAppSnackBar(context, 'Contact deleted');
    }
  }

  Future<void> _openContactDialog(
    BuildContext context,
    List<CategoryModel> categories, {
    ContactModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final bizCtrl = TextEditingController(
      text: existing?.organizationName ?? '',
    );
    final personCtrl = TextEditingController(
      text: existing?.contactPerson ?? '',
    );
    final mobileCtrl = TextEditingController(
      text: existing?.mobileNumber ?? '+91',
    );
    final cityCtrl = TextEditingController(text: existing?.city ?? 'Pune');
    final typeCtrl = TextEditingController(
      text: existing?.contactType ?? 'Owner',
    );
    final proofCtrl = TextEditingController(
      text: existing?.consentProof ?? 'WEB-FORM-2026',
    );
    var catName =
        existing?.categoryName ??
        (categories.isNotEmpty ? categories.first.name : 'Hospitals');
    var consent = existing?.consentStatus ?? ConsentStatus.approved;
    var isDnd = existing?.isDnd ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Contact' : 'Edit Contact'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 500),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: bizCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Organization / Hospital Name *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: personCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Contact Person *',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: mobileCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number (+91XXXXXXXXXX) *',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().length < 10) {
                          return 'Enter valid mobile number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: cityCtrl,
                            decoration: const InputDecoration(
                              labelText: 'City',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: typeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Contact Type',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: catName,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final c in categories)
                          DropdownMenuItem(value: c.name, child: Text(c.name)),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => catName = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ConsentStatus>(
                      isExpanded: true,
                      initialValue: consent,
                      decoration: const InputDecoration(
                        labelText: 'Consent Status',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: ConsentStatus.approved,
                          child: Text('approved (Verified Consent)'),
                        ),
                        DropdownMenuItem(
                          value: ConsentStatus.pending,
                          child: Text('pending (Verification Needed)'),
                        ),
                        DropdownMenuItem(
                          value: ConsentStatus.revoked,
                          child: Text('revoked (Opt-out)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => consent = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: proofCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Consent Proof Reference ID',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isDnd,
                      onChanged: (v) => setDialogState(() => isDnd = v),
                      title: const Text('DND / Blocked Flag'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final matchedCat = categories
                    .where((c) => c.name == catName)
                    .firstOrNull;
                if (existing == null) {
                  await context.read<ContactsCubit>().addContact(
                    ContactModel(
                      id: 'cnt_${DateTime.now().millisecondsSinceEpoch}',
                      organizationName: bizCtrl.text.trim(),
                      contactPerson: personCtrl.text.trim(),
                      mobileNumber: mobileCtrl.text.trim(),
                      city: cityCtrl.text.trim(),
                      categoryId: matchedCat?.id ?? '1',
                      categoryName: catName,
                      contactType: typeCtrl.text.trim(),
                      source: 'Admin Manual Entry',
                      consentStatus: consent,
                      consentDate: '2026-12-08',
                      consentProof: proofCtrl.text.trim(),
                      isDnd: isDnd,
                      isSuppressed: isDnd,
                    ),
                  );
                  if (context.mounted) {
                    showAppSnackBar(context, 'Contact saved');
                  }
                } else {
                  context.read<ContactsCubit>().updateContact(
                    existing.copyWith(
                      organizationName: bizCtrl.text.trim(),
                      contactPerson: personCtrl.text.trim(),
                      mobileNumber: mobileCtrl.text.trim(),
                      city: cityCtrl.text.trim(),
                      categoryId: matchedCat?.id ?? existing.categoryId,
                      categoryName: catName,
                      contactType: typeCtrl.text.trim(),
                      consentStatus: consent,
                      consentProof: proofCtrl.text.trim(),
                      isDnd: isDnd,
                      isSuppressed: isDnd,
                    ),
                  );
                  showAppSnackBar(context, 'Contact updated');
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Save Contact' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}
