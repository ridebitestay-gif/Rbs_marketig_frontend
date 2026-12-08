import 'package:flutter/material.dart';
import '../responsive/responsive.dart';
import '../theme/app_theme.dart';
import 'empty_state_widget.dart';
import 'saas_card.dart';

/// Responsive table:
/// - Desktop/Tablet: clean horizontally scrollable table with pagination.
/// - Mobile: adaptive stacked card list so columns NEVER overlap or clip.
class ResponsivePaginatedCollection<T> extends StatefulWidget {
  const ResponsivePaginatedCollection({
    super.key,
    required this.items,
    required this.columns,
    required this.rowBuilder,
    required this.mobileCardBuilder,
    this.rowsPerPage = 6,
    this.emptyTitle = 'No records found',
    this.emptyMessage = 'Try adjusting your search or filter criteria.',
    this.emptyIcon = Icons.inbox_outlined,
  });

  final List<T> items;
  final List<DataColumn> columns;
  final DataRow Function(T item) rowBuilder;
  final Widget Function(T item) mobileCardBuilder;
  final int rowsPerPage;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  State<ResponsivePaginatedCollection<T>> createState() =>
      _ResponsivePaginatedCollectionState<T>();
}

class _ResponsivePaginatedCollectionState<T>
    extends State<ResponsivePaginatedCollection<T>> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return EmptyStateWidget(
        icon: widget.emptyIcon,
        title: widget.emptyTitle,
        message: widget.emptyMessage,
      );
    }

    final totalPages = (widget.items.length / widget.rowsPerPage).ceil();
    final safePage = _page.clamp(0, totalPages - 1);
    final start = safePage * widget.rowsPerPage;
    final end = (start + widget.rowsPerPage).clamp(0, widget.items.length);
    final pageItems = widget.items.sublist(start, end);

    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isMobile)
          Column(
            children: [
              for (var i = 0; i < pageItems.length; i++) ...[
                widget.mobileCardBuilder(pageItems[i]),
                if (i < pageItems.length - 1) const SizedBox(height: 10),
              ],
            ],
          )
        else
          SaasCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFF8FAFC),
                        ),
                        headingTextStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                        dataRowMinHeight: 54,
                        dataRowMaxHeight: 72,
                        columnSpacing: 22,
                        horizontalMargin: 18,
                        dividerThickness: 0.7,
                        columns: widget.columns,
                        rows: [
                          for (final item in pageItems) widget.rowBuilder(item),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 12),
        SaasCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Showing ${start + 1}–$end of ${widget.items.length} records',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: safePage > 0
                        ? () => setState(() => _page = safePage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    'Page ${safePage + 1} of $totalPages',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: safePage < totalPages - 1
                        ? () => setState(() => _page = safePage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
