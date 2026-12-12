import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_data_table.dart';
import '../../../core/widgets/saas_card.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../consent_dnd/cubit/consent_dnd_cubit.dart';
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
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<CategoriesCubit>().loadCategories();
      context.read<ContactsCubit>().loadContacts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = context.watch<ContactsCubit>().state;
    final contacts = contactsState.items;
    final categories = context.watch<CategoriesCubit>().state.items;

    final filtered = contacts.where((c) {
      final matchesSearch =
          _search.isEmpty ||
          c.organizationName.toLowerCase().contains(_search.toLowerCase()) ||
          c.contactPerson.toLowerCase().contains(_search.toLowerCase()) ||
          c.mobileNumber.contains(_search) ||
          c.city.toLowerCase().contains(_search.toLowerCase());
      final matchesCategory =
          _categoryFilter == 'ALL' || c.categoryId == _categoryFilter;
      final matchesEligibility = switch (_eligibilityFilter) {
        'ELIGIBLE' => c.isEligibleForCalling,
        'PENDING' => c.consentStatus == ConsentStatus.pending,
        'BLOCKED' =>
          c.isDnd || c.isSuppressed || c.consentStatus == ConsentStatus.revoked,
        _ => true,
      };
      return matchesSearch && matchesCategory && matchesEligibility;
    }).toList();

    final pendingInView = filtered
        .where(
          (c) =>
              c.consentStatus == ConsentStatus.pending &&
              !c.isDnd &&
              !c.isSuppressed,
        )
        .toList();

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
            if (pendingInView.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title:
                        'Approve Consent for ${pendingInView.length} Contacts?',
                    message:
                        'Records voice consent_status=approved via POST /consents for all pending non-DND contacts shown in the current filter.',
                    confirmLabel: 'Approve All (${pendingInView.length})',
                  );
                  if (!ok || !context.mounted) return;
                  final (count, err) = await context
                      .read<ConsentDndCubit>()
                      .approveContactsBulk([
                        for (final c in pendingInView) c.id,
                      ]);
                  if (!context.mounted) return;
                  showAppSnackBar(
                    context,
                    err != null
                        ? 'Approved $count contacts (last error: $err)'
                        : 'Approved voice consent for $count contacts',
                    isError: count == 0 && err != null,
                  );
                },
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text('Approve Pending (${pendingInView.length})'),
              ),
            OutlinedButton.icon(
              onPressed: () => context.read<ContactsCubit>().loadContacts(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/csv-import'),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('CSV Import'),
            ),
            ElevatedButton.icon(
              onPressed: categories.isEmpty
                  ? null
                  : () => _openAddContactDialog(context, categories),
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
                  initialValue:
                      _categoryFilter == 'ALL' ||
                          categories.any((c) => c.id == _categoryFilter)
                      ? _categoryFilter
                      : 'ALL',
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    const DropdownMenuItem(
                      value: 'ALL',
                      child: Text('All Categories'),
                    ),
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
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
        if (contactsState.isLoading)
          const LoadingStateWidget(message: 'Loading contacts...')
        else if (contactsState.errorMessage != null && contacts.isEmpty)
          ErrorStateWidget(
            message: contactsState.errorMessage!,
            onRetry: () => context.read<ContactsCubit>().loadContacts(),
          )
        else
          ResponsivePaginatedCollection<ContactModel>(
            items: filtered,
            rowsPerPage: 6,
            emptyTitle: 'No contacts found',
            emptyMessage: 'Add a contact or import a CSV file.',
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
                        contact.organizationName.isEmpty
                            ? 'Partner'
                            : contact.organizationName,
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
                  OutlinedButton.icon(
                    onPressed: () => _openConsentDialog(context, contact),
                    icon: const Icon(Icons.verified_user_outlined, size: 16),
                    label: const Text('Consent'),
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
                        contact.organizationName.isEmpty
                            ? 'Partner'
                            : contact.organizationName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      _consentBadge(contact),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${contact.contactPerson} (${contact.contactType})'),
                  const SizedBox(height: 4),
                  Text(
                    '${contact.mobileNumber} • ${contact.city} • ${contact.categoryName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openConsentDialog(context, contact),
                    icon: const Icon(Icons.verified_user_outlined, size: 16),
                    label: const Text('Record Consent'),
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

  Future<void> _openConsentDialog(
    BuildContext context,
    ContactModel contact,
  ) async {
    var channel = ConsentChannel.voice;
    var status = ConsentStatus.approved;
    final sourceCtrl = TextEditingController(text: 'admin_verification');
    final proofCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Record Consent • ${contact.mobileNumber}'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<ConsentChannel>(
                  isExpanded: true,
                  initialValue: channel,
                  decoration: const InputDecoration(labelText: 'channel'),
                  items: [
                    for (final c in ConsentChannel.values)
                      DropdownMenuItem(value: c, child: Text(c.apiValue)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => channel = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<ConsentStatus>(
                  isExpanded: true,
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'status'),
                  items: [
                    for (final s in ConsentStatus.values)
                      DropdownMenuItem(value: s, child: Text(s.apiValue)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: sourceCtrl,
                  decoration: const InputDecoration(labelText: 'source *'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: proofCtrl,
                  decoration: const InputDecoration(
                    labelText: 'proof_reference (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final err = await context.read<ConsentDndCubit>().recordConsent(
                  contactId: contact.id,
                  channel: channel,
                  status: status,
                  source: sourceCtrl.text.trim(),
                  proofReference: proofCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    err ?? 'Consent recorded via POST /consents',
                    isError: err != null,
                  );
                }
              },
              child: const Text('Save Consent'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAddContactDialog(
    BuildContext context,
    List<CategoryModel> categories,
  ) async {
    final formKey = GlobalKey<FormState>();
    final bizCtrl = TextEditingController();
    final personCtrl = TextEditingController();
    final mobileCtrl = TextEditingController(text: '+91');
    final cityCtrl = TextEditingController();
    final typeCtrl = TextEditingController();
    final sourceCtrl = TextEditingController(text: 'admin_manual');
    var catId = categories.first.id;
    var consent = ConsentStatus.approved;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Contact (POST /contacts)'),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 500),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: catId,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                      ),
                      items: [
                        for (final c in categories)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => catId = v);
                      },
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
                    TextFormField(
                      controller: bizCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Organization / Hospital Name',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: personCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Contact Person',
                      ),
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
                    TextFormField(
                      controller: sourceCtrl,
                      decoration: const InputDecoration(labelText: 'Source'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ConsentStatus>(
                      isExpanded: true,
                      initialValue: consent,
                      decoration: const InputDecoration(
                        labelText: 'consent_status',
                      ),
                      items: [
                        for (final s in ConsentStatus.values)
                          DropdownMenuItem(value: s, child: Text(s.apiValue)),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => consent = v);
                      },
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
                    .where((c) => c.id == catId)
                    .firstOrNull;
                final err = await context.read<ContactsCubit>().addContact(
                  ContactModel(
                    id: '',
                    organizationName: bizCtrl.text.trim(),
                    contactPerson: personCtrl.text.trim(),
                    mobileNumber: mobileCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    categoryId: catId,
                    categoryName: matchedCat?.name ?? 'General',
                    contactType: typeCtrl.text.trim(),
                    source: sourceCtrl.text.trim(),
                    consentStatus: consent,
                    consentDate: '',
                    consentProof: '',
                    isDnd: false,
                    isSuppressed: false,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    err ?? 'Contact added',
                    isError: err != null,
                  );
                }
              },
              child: const Text('Save Contact'),
            ),
          ],
        ),
      ),
    );
  }
}
