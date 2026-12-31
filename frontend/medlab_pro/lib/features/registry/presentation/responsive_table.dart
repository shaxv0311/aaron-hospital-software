// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../config.dart';

class ResponsiveTableColumn {
  const ResponsiveTableColumn({
    required this.label,
    this.header,
    required this.minWidth,
    this.flex = 0,
    this.alignment = Alignment.centerLeft,
  });

  final String label;
  final Widget? header;
  final double minWidth;
  final double flex;
  final Alignment alignment;
}

class ResolvedTableLayout {
  const ResolvedTableLayout({
    required this.columnWidths,
    required this.tableWidth,
    required this.minTableWidth,
    required this.scrollsHorizontally,
  });

  final List<double> columnWidths;
  final double tableWidth;
  final double minTableWidth;
  final bool scrollsHorizontally;
}

ResolvedTableLayout resolveTableWidths(
  List<ResponsiveTableColumn> columns,
  double availableWidth,
) {
  final minTableWidth = columns.fold<double>(
    0,
    (sum, col) => sum + col.minWidth,
  );
  if (!availableWidth.isFinite || availableWidth < minTableWidth) {
    return ResolvedTableLayout(
      columnWidths: [for (final col in columns) col.minWidth],
      tableWidth: minTableWidth,
      minTableWidth: minTableWidth,
      scrollsHorizontally: true,
    );
  }

  final extra = availableWidth - minTableWidth;
  final totalFlex = columns.fold<double>(
    0,
    (sum, col) => sum + (col.flex > 0 ? col.flex : 0),
  );
  final widths = [for (final col in columns) col.minWidth];

  if (totalFlex > 0) {
    final flexIndices = <int>[
      for (var i = 0; i < columns.length; i++)
        if (columns[i].flex > 0) i,
    ];
    double allocatedExtra = 0;
    for (var j = 0; j < flexIndices.length - 1; j++) {
      final idx = flexIndices[j];
      final rawAdd = extra * (columns[idx].flex / totalFlex);
      final flooredAdd = (rawAdd * 100).floorToDouble() / 100;
      widths[idx] += flooredAdd;
      allocatedExtra += flooredAdd;
    }
    final lastIdx = flexIndices.last;
    final remaining = ((extra - allocatedExtra) * 100).floorToDouble() / 100;
    if (remaining > 0) {
      widths[lastIdx] += remaining;
    }
  } else if (columns.isNotEmpty) {
    final remaining = (extra * 100).floorToDouble() / 100;
    if (remaining > 0) {
      widths[0] += remaining;
    }
  }

  return ResolvedTableLayout(
    columnWidths: widths,
    tableWidth: availableWidth,
    minTableWidth: minTableWidth,
    scrollsHorizontally: false,
  );
}

class ResponsiveDataTable extends StatefulWidget {
  const ResponsiveDataTable({
    required this.columns,
    required this.rows,
    this.emptyMessage = 'No matching records',
    this.cellPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.rowPadding,
    this.headerHeight = 44,
    this.minRowHeight = 48,
    this.headingColor = surface,
    this.showHeaderBorder = true,
    super.key,
  });

  final List<ResponsiveTableColumn> columns;
  final List<List<Widget>> rows;
  final String emptyMessage;
  final EdgeInsets cellPadding;
  final EdgeInsets? rowPadding;
  final double headerHeight;
  final double minRowHeight;
  final Color headingColor;
  final bool showHeaderBorder;

  @override
  State<ResponsiveDataTable> createState() => _ResponsiveDataTableState();
}

class _ResponsiveDataTableState extends State<ResponsiveDataTable> {
  final ScrollController _horizontalController = ScrollController(
    keepScrollOffset: false,
  );

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.columns;
    final rows = widget.rows;
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              widget.emptyMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    const borderColor = Color(0xffd8e5e3);
    const headingStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xff3d4948),
    );
    const bodyStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 13,
      color: Color(0xff171d1c),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = resolveTableWidths(columns, constraints.maxWidth);

        Widget buildHeader() => Container(
          width: layout.tableWidth,
          constraints: BoxConstraints(minHeight: widget.headerHeight),
          decoration: BoxDecoration(
            color: widget.headingColor,
            border: widget.showHeaderBorder
                ? const Border(bottom: BorderSide(color: borderColor))
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < columns.length; i++)
                SizedBox(
                  width: layout.columnWidths[i],
                  child: Padding(
                    padding: widget.cellPadding,
                    child: Align(
                      alignment: columns[i].alignment,
                      child: DefaultTextStyle(
                        style: headingStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: columns[i].header ?? Text(columns[i].label),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );

        Widget buildRow(int rowIndex) {
          final cells = rows[rowIndex];
          return Container(
            width: layout.tableWidth,
            constraints: BoxConstraints(minHeight: widget.minRowHeight),
            decoration: BoxDecoration(
              color: Colors.white,
              border: rowIndex < rows.length - 1
                  ? const Border(bottom: BorderSide(color: borderColor))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < columns.length; i++)
                  SizedBox(
                    width: layout.columnWidths[i],
                    child: Padding(
                      padding: widget.rowPadding ?? widget.cellPadding,
                      child: Align(
                        alignment: columns[i].alignment,
                        child: DefaultTextStyle(
                          style: bodyStyle,
                          child: i < cells.length
                              ? cells[i]
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        final Widget body = constraints.hasBoundedHeight
            ? Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: rows.length,
                  itemBuilder: (_, index) => buildRow(index),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [for (var i = 0; i < rows.length; i++) buildRow(i)],
              );

        return Scrollbar(
          controller: _horizontalController,
          thumbVisibility: layout.scrollsHorizontally,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            physics: layout.scrollsHorizontally
                ? const ClampingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            child: SizedBox(
              width: layout.tableWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [buildHeader(), body],
              ),
            ),
          ),
        );
      },
    );
  }
}

const int kTablePageSize = 12;

int clampTablePage(
  int page,
  int totalRecords, {
  int pageSize = kTablePageSize,
}) {
  if (totalRecords <= 0) return 1;
  final totalPages = ((totalRecords - 1) ~/ pageSize) + 1;
  return page.clamp(1, totalPages);
}

List<T> sliceTablePage<T>(
  List<T> items,
  int page, {
  int pageSize = kTablePageSize,
}) {
  if (items.isEmpty) return const [];
  final safePage = clampTablePage(page, items.length, pageSize: pageSize);
  final start = (safePage - 1) * pageSize;
  return items.skip(start).take(pageSize).toList();
}

List<int?> buildPaginationNumbers(int currentPage, int totalPages) {
  if (totalPages <= 0) return const [];
  if (totalPages <= 7) {
    return [for (var i = 1; i <= totalPages; i++) i];
  }
  final pages = <int>{1, totalPages};
  if (currentPage <= 3) {
    pages.addAll([2, 3, 4]);
  } else if (currentPage >= totalPages - 2) {
    pages.addAll([totalPages - 3, totalPages - 2, totalPages - 1]);
  } else {
    pages.addAll([currentPage - 1, currentPage, currentPage + 1]);
  }
  final sorted = pages.toList()..sort();
  final result = <int?>[];
  for (var i = 0; i < sorted.length; i++) {
    if (i > 0 && sorted[i] - sorted[i - 1] > 1) {
      result.add(null);
    }
    result.add(sorted[i]);
  }
  return result;
}

class PaginationFooter extends StatelessWidget {
  const PaginationFooter({
    required this.totalRecords,
    required this.currentPage,
    required this.onPageChanged,
    this.pageSize = kTablePageSize,
    this.padding = const EdgeInsets.only(top: 12),
    super.key,
  });

  final int totalRecords;
  final int currentPage;
  final ValueChanged<int> onPageChanged;
  final int pageSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final totalPages = totalRecords <= 0
        ? 0
        : ((totalRecords - 1) ~/ pageSize) + 1;
    final safePage = totalPages == 0 ? 1 : currentPage.clamp(1, totalPages);
    final start = totalRecords == 0 ? 0 : (safePage - 1) * pageSize + 1;
    final end = totalRecords == 0
        ? 0
        : (safePage * pageSize).clamp(0, totalRecords);
    final rangeLabel = 'Showing $start–$end of $totalRecords records';
    final numbers = buildPaginationNumbers(safePage, totalPages);

    Widget pageButton({
      required String label,
      required VoidCallback? onPressed,
      bool active = false,
      String? keyName,
    }) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: OutlinedButton(
          key: keyName == null ? null : ValueKey(keyName),
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(34, 32),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: active ? teal : Colors.white,
            foregroundColor: active ? Colors.white : const Color(0xff171d1c),
            disabledForegroundColor: const Color(0xff9aa5a3),
            side: BorderSide(color: active ? teal : const Color(0xffd8e5e3)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: 'Previous page',
          child: pageButton(
            label: 'Previous',
            onPressed: totalPages > 0 && safePage > 1
                ? () => onPageChanged(safePage - 1)
                : null,
          ),
        ),
        for (final item in numbers)
          if (item == null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '...',
                style: TextStyle(fontSize: 12, color: Color(0xff3d4948)),
              ),
            )
          else
            pageButton(
              label: '$item',
              active: item == safePage,
              onPressed: item == safePage ? null : () => onPageChanged(item),
            ),
        Tooltip(
          message: 'Next page',
          child: pageButton(
            label: 'Next',
            onPressed: totalPages > 0 && safePage < totalPages
                ? () => onPageChanged(safePage + 1)
                : null,
          ),
        ),
      ],
    );

    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final summary = Text(
            rangeLabel,
            style: const TextStyle(fontSize: 12, color: Color(0xff3d4948)),
          );
          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                summary,
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: controls,
                  ),
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: summary),
              controls,
            ],
          );
        },
      ),
    );
  }
}
