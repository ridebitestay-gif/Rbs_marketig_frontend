import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/saas_card.dart';
import '../cubit/categories_cubit.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CategoriesCubit>().loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catState = context.watch<CategoriesCubit>().state;
    final filtered = catState.items
        .where(
          (c) =>
              c.name.toLowerCase().contains(_search.toLowerCase()) ||
              c.description.toLowerCase().contains(_search.toLowerCase()),
        )
        .toList();
    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Category Management',
          subtitle:
              'Organize partner outreach segments (GET/POST/PUT/DELETE /categories).',
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.read<CategoriesCubit>().loadCategories(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openCategoryDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Category'),
            ),
          ],
        ),
        SaasCard(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search categories or sub-categories...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        const SizedBox(height: 16),
        if (catState.isLoading)
          const LoadingStateWidget(message: 'Loading categories...')
        else if (catState.errorMessage != null && catState.items.isEmpty)
          ErrorStateWidget(
            message: catState.errorMessage!,
            onRetry: () => context.read<CategoriesCubit>().loadCategories(),
          )
        else if (filtered.isEmpty)
          EmptyStateWidget(
            icon: Icons.category_outlined,
            title: 'No categories found',
            message:
                'Create a new partner category to segment contacts and campaigns.',
            actionLabel: 'Add Category',
            onAction: () => _openCategoryDialog(context),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 14.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final cat in filtered)
                    SizedBox(
                      width: cardWidth,
                      child: SaasCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    _iconFor(cat.iconName),
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${cat.contactCount} contacts • slug: ${cat.slug}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: cat.isActive ? 'ACTIVE' : 'INACTIVE',
                                  color: cat.isActive
                                      ? AppColors.success
                                      : AppColors.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              cat.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final sub in cat.subCategories)
                                  Chip(
                                    label: Text(sub),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Switch(
                                      value: cat.isActive,
                                      onChanged: (_) async {
                                        final err = await context
                                            .read<CategoriesCubit>()
                                            .toggleActive(cat.id);
                                        if (context.mounted) {
                                          showAppSnackBar(
                                            context,
                                            err ?? '${cat.name} status updated',
                                            isError: err != null,
                                          );
                                        }
                                      },
                                    ),
                                    const Text(
                                      'Enabled',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ],
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _openCategoryDialog(
                                        context,
                                        existing: cat,
                                      ),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Edit'),
                                    ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.danger,
                                      ),
                                      onPressed: () async {
                                        final ok = await showConfirmDialog(
                                          context,
                                          title: 'Delete Category',
                                          message:
                                              'Are you sure you want to delete "${cat.name}"?',
                                          confirmLabel: 'Delete',
                                          isDanger: true,
                                        );
                                        if (ok && context.mounted) {
                                          final err = await context
                                              .read<CategoriesCubit>()
                                              .deleteCategory(cat.id);
                                          if (context.mounted) {
                                            showAppSnackBar(
                                              context,
                                              err ??
                                                  'Category "${cat.name}" deleted',
                                              isError: err != null,
                                            );
                                          }
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                      ),
                                      label: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Future<void> _openCategoryDialog(
    BuildContext context, {
    CategoryModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final subsCtrl = TextEditingController(
      text: existing?.subCategories.join(', ') ?? '',
    );
    var iconName = existing?.iconName ?? 'local_hospital';
    var isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Create New Category' : 'Edit Category',
          ),
          content: SizedBox(
            width: Responsive.dialogWidth(ctx, maxWidth: 480),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Category Name *',
                        hintText: 'e.g., Pharmacies',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Category name is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText: 'Target audience description',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Description is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: subsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Sub-categories (comma separated)',
                        hintText: 'Clinics, Diagnostic Centres, Nursing Homes',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: iconName,
                      decoration: const InputDecoration(labelText: 'Icon'),
                      items: const [
                        DropdownMenuItem(
                          value: 'local_hospital',
                          child: Text('Hospital / Medical'),
                        ),
                        DropdownMenuItem(
                          value: 'hotel',
                          child: Text('Hotel / Stay'),
                        ),
                        DropdownMenuItem(
                          value: 'restaurant',
                          child: Text('Restaurant / Food'),
                        ),
                        DropdownMenuItem(
                          value: 'directions_car',
                          child: Text('Drivers / Fleet'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => iconName = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isActive,
                      onChanged: (v) => setDialogState(() => isActive = v),
                      title: const Text('Category Active'),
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
                final subs = subsCtrl.text
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();
                final name = nameCtrl.text.trim();
                final slug = name.toLowerCase().replaceAll(RegExp(r'\s+'), '-');
                String? err;
                if (existing == null) {
                  err = await context.read<CategoriesCubit>().addCategory(
                    CategoryModel(
                      id: '',
                      name: name,
                      slug: slug,
                      description: descCtrl.text.trim(),
                      subCategories: subs,
                      contactCount: 0,
                      isActive: isActive,
                      iconName: iconName,
                    ),
                  );
                } else {
                  err = await context.read<CategoriesCubit>().updateCategory(
                    existing.copyWith(
                      name: name,
                      slug: slug,
                      description: descCtrl.text.trim(),
                      subCategories: subs,
                      isActive: isActive,
                      iconName: iconName,
                    ),
                  );
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  showAppSnackBar(
                    context,
                    err ?? 'Category "$name" saved',
                    isError: err != null,
                  );
                }
              },
              child: Text(existing == null ? 'Create' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String name) {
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
