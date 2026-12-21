import 'package:material_ui/material_ui.dart';

import '../core/app_dialog.dart';
import '../core/app_dropdown.dart';
import '../core/brand_colors.dart';
import '../data/category_store.dart';
import '../data/raw_input_store.dart';
import 'csv_export.dart';
import 'results_view.dart';
import 'search_box.dart';
import 'search_service.dart';

/// Browse saved quotes by category: a category dropdown on top, the quotes
/// of the selected one below.
class LibraryView extends StatefulWidget {
  const LibraryView({
    super.key,
    required this.quotes,
    required this.categories,
    required this.onClose,
    required this.onDelete,
  });

  final RawInputStore quotes;
  final List<Category> categories;
  final VoidCallback onClose;

  /// Deletes the quote everywhere it is stored.
  final Future<void> Function(RawInput quote) onDelete;

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  Category? _category; // null = All
  SearchResults? _results;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final category = _category;
    final found = await widget.quotes.keyword('', categoryId: category?.id);
    if (!mounted || category != _category) return; // a newer pick won
    setState(
      () => _results = SearchResults(
        query: SearchQuery(
          text: '',
          category: category,
          mode: MatchMode.keyword,
        ),
        quotes: found,
      ),
    );
  }

  /// Exports what is currently listed (respects the category filter).
  Future<void> _export(SearchResults results) async {
    String message;
    try {
      final path = await exportQuotesCsv(results.quotes, widget.categories);
      message = 'Saved to $path';
    } on Object catch (e) {
      message = 'Export failed: $e';
    }
    if (!mounted) return;
    await showAppDialog(
      context,
      title: 'Export as CSV',
      content: SelectableText(message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    if (results == null) return const SizedBox.shrink();
    return ResultsView(
      results: results,
      categories: widget.categories,
      onClose: widget.onClose,
      onDelete: (q) async {
        await widget.onDelete(q);
        await _load();
      },
      header: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
        child: Row(
          children: [
            const Text('Category'),
            const SizedBox(width: 12),
            AppDropdown<Category>(
              items: widget.categories,
              selected: _category,
              labelOf: (c) => c.name,
              nullLabel: 'All',
              onChanged: (c) {
                setState(() => _category = c);
                _load();
              },
            ),
            const Spacer(),
            Text(
              '${results.quotes.length} ${results.quotes.length == 1 ? 'result' : 'results'}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: BrandColors.text,
                side: BorderSide(
                  color: BrandColors.text.withValues(alpha: 0.3),
                ),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: results.quotes.isEmpty ? null : () => _export(results),
              child: const Text('Export CSV'),
            ),
          ],
        ),
      ),
    );
  }
}
