import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/l10n/app_localizations.dart';

class PaginationFooter extends StatelessWidget {
  final dynamic pagination;
  final Function? onPageChanged;

  const PaginationFooter({super.key, required this.pagination, this.onPageChanged});

  Widget pageButton(BuildContext context, { required int page, required int currentPage }) {
    final cs = ColorScheme.of(context);
    return TextButton(
      onPressed: onPageChanged == null ? null : () => page == currentPage ? null : onPageChanged!(page),
      style: page == currentPage ? FilledButton.styleFrom(
        backgroundColor: cs.primary,
        textStyle: TextStyle(color: cs.onPrimary),
        padding: .zero,
        sizeVariant: .xSmall,
        minimumSize: .fromRadius(16)
      ) : TextButton.styleFrom(
        padding: .zero,
        sizeVariant: .xSmall,
        minimumSize: .fromRadius(16)
      ),
      child: Text(
        page.toString(),
      ),
    );
  }

  Widget customPageButton(BuildContext context, { String? text, required int pages, required int currentPage }) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: .zero,
        sizeVariant: .xSmall,
        minimumSize: .fromRadius(16)
      ),
      onPressed: onPageChanged == null ? null : () async {
        final newPage = await CustomPageDialog.show(context, currentPage: currentPage, pages: pages);
        if (newPage != null) {
          onPageChanged!(newPage);
        }
      },
      child: Text(text ?? "...")
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = (pagination.total / pagination.pageSize).ceil();
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: LayoutBuilder(
        builder: (context, constraints) {

          final surround = constraints.maxWidth > 600 ? 2 : 1;
          final minimal = constraints.maxWidth < 450;

          return Row(
            mainAxisAlignment: .center,
            children: [
              IconButton(
                padding: .zero,
                onPressed: pagination.currentPage <= 1 ? null : () {
                  if (onPageChanged != null) {
                    onPageChanged!(pagination.currentPage - 1);
                  }
                },
                icon: const Icon(Icons.chevron_left),
              ),

              if (minimal) ... [
                customPageButton(context, pages: pages, currentPage: pagination.currentPage, text: "${pagination.currentPage} / $pages")
              ] else ... [
                if (pagination.currentPage - surround > 1)
                  pageButton(context, page: 1, currentPage: pagination.currentPage),

                if (pagination.currentPage > 2 + surround)
                  customPageButton(context, pages: pages, currentPage: pagination.currentPage),

                for (var i = max(1, pagination.currentPage - surround); i <= min(pages, pagination.currentPage + surround); i++)
                  pageButton(context, page: i, currentPage: pagination.currentPage),

                if (pagination.currentPage < pages - surround - 1)
                  customPageButton(context, pages: pages, currentPage: pagination.currentPage),

                if (pagination.currentPage + surround < pages)
                  pageButton(context, page: pages, currentPage: pagination.currentPage),
              ],

              IconButton(
                padding: EdgeInsets.zero,
                onPressed: pagination.currentPage >= pages ? null : () {
                  if (onPageChanged != null) {
                    onPageChanged!(pagination.currentPage + 1);
                  }
                },
                icon: const Icon(Icons.chevron_right)
              ),
            ],
          );
        }
      ),
    );
  }
}

class CustomPageDialog extends StatefulWidget {
  final int currentPage;
  final int pages;
  final Function(int) setPage;

  const CustomPageDialog({
    super.key,
    required this.currentPage,
    required this.pages,
    required this.setPage
  });

  @override
  State<StatefulWidget> createState() => _CustomPageDialogState();

  static Future<int?> show(BuildContext context, { required int currentPage, required int pages }) async {
    return showDialog<int?>(
      context: context,
      builder: (context) {
        return Dialog(
          constraints: BoxConstraints(maxWidth: 400),
          child: CustomPageDialog(
            currentPage: currentPage,
            pages: pages,
            setPage: (page) {
              Navigator.pop(context, page);
            }
          ),
        );
      }
    );
  }
}

class _CustomPageDialogState extends State<CustomPageDialog> {

  late double page = widget.currentPage.roundToDouble();
  late final _lm = AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .center,
      children: [
        Padding(
          padding: .only(top: 8),
          child: Text(_lm.pagination_select_page),
        ),
        Slider(
          value: page.roundToDouble(),
          onChanged: (newPage) {
            setState(() {
              page = newPage;
            });
          },
          onChangeEnd: (page) {
            widget.setPage(page.round());
          },
          label: _lm.pagination_page(page.round()),
          showValueIndicator: .alwaysVisible,
          min: 1,
          max: widget.pages.roundToDouble(),
          divisions: widget.pages - 1,
          secondaryTrackValue: widget.currentPage.roundToDouble(),
        ),
      ],
    );
  }
}