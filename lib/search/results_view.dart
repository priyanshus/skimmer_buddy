import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_dialog.dart';
import '../core/brand_colors.dart';
import '../core/key_badge.dart';
import '../data/category_store.dart';
import '../data/raw_input_store.dart';
import 'search_box.dart';
import 'search_service.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "Where · date", e.g. "Chrome · 12 Nov 2026".
String _origin(RawInput q) {
  final where = q.app ?? q.source;
  return where == null ? _date(q.createdAt) : '$where · ${_date(q.createdAt)}';
}

/// What gets copied: the quote followed by where and when it was captured.
String attributedQuote(RawInput q) => '“${q.text}”\n— ${_origin(q)}';

/// Search results: summary line, selectable list, keyboard hints.
/// Up/Down move, Enter copies with attribution, Esc closes.
class ResultsView extends StatefulWidget {
  const ResultsView({
    super.key,
    required this.results,
    required this.categories,
    this.onChangeFilters,
    required this.onClose,
    this.header,
    this.onDelete,
  });

  final SearchResults results;
  final List<Category> categories;

  /// Null hides the back arrow and the "Change filters" link.
  final VoidCallback? onChangeFilters;
  final VoidCallback onClose;

  /// Replaces the default query header (the library puts category chips here).
  final Widget? header;

  /// Called after the user confirms; null hides the delete button.
  final Future<void> Function(RawInput quote)? onDelete;

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> {
  static const _highlight = Color(0xFFFBE0B8);

  /// Meaning search is ranked, so only the best few show up front.
  static const _pageSize = 5;

  var _selected = 0;
  var _shown = _pageSize;
  late List<GlobalKey> _keys = _newKeys();

  List<GlobalKey> _newKeys() => [
    for (final _ in widget.results.quotes) GlobalKey(),
  ];

  @override
  void didUpdateWidget(ResultsView old) {
    super.didUpdateWidget(old);
    if (old.results != widget.results) {
      _selected = 0;
      _shown = _pageSize;
      _keys = _newKeys();
    }
  }

  String _categoryName(int? id) {
    for (final c in widget.categories) {
      if (c.id == id) return c.name;
    }
    return 'Uncategorized';
  }

  bool get _paged {
    final q = widget.results.query;
    return q.mode == MatchMode.meaning && q.text.isNotEmpty;
  }

  List<RawInput> get _visible {
    final all = widget.results.quotes;
    return _paged ? all.take(_shown).toList() : all;
  }

  void _move(int delta) {
    final n = _visible.length;
    if (n == 0) return;
    setState(() => _selected = (_selected + delta).clamp(0, n - 1));
    final ctx = _keys[_selected].currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx);
  }

  Future<void> _confirmDelete(RawInput q) async {
    final ok = await showAppDialog(
      context,
      title: 'Delete this quote?',
      content: Text(q.text, maxLines: 4, overflow: TextOverflow.ellipsis),
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (ok) await widget.onDelete!(q);
  }

  Future<void> _copy(RawInput q) async {
    await Clipboard.setData(ClipboardData(text: attributedQuote(q)));
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final quotes = widget.results.quotes;
    final visible = _visible;
    final hidden = quotes.length - visible.length;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (quotes.isNotEmpty) _copy(quotes[_selected]);
        },
      },
      child: Focus(
        autofocus: true,
        child: Material(
          color: BrandColors.background,
          shape: Border.all(color: BrandColors.text.withValues(alpha: 0.2)),
          child: DefaultTextStyle(
            style: const TextStyle(color: BrandColors.text, fontSize: 13),
            child: Column(
              children: [
                widget.header ?? _header(),
                if (widget.header == null) _summary(),
                Expanded(
                  child: quotes.isEmpty
                      ? const Center(child: Text('No quotes found'))
                      : ListView.builder(
                          itemCount: visible.length + (hidden > 0 ? 1 : 0),
                          itemBuilder: (_, i) => i < visible.length
                              ? _row(i, visible[i])
                              : _showMore(hidden),
                        ),
                ),
                _footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _showMore(int hidden) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Center(
      child: TextButton(
        onPressed: () => setState(() => _shown += _pageSize),
        child: Text('Show more ($hidden)'),
      ),
    ),
  );

  Widget _header() {
    final q = widget.results.query;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to search',
            icon: const Icon(Icons.arrow_back, size: 22),
            onPressed: widget.onChangeFilters,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: BrandColors.text.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                q.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _pill(q.category?.name ?? 'All', filled: true),
        ],
      ),
    );
  }

  Widget _summary() {
    final q = widget.results.query;
    final n = widget.results.quotes.length;
    final where = q.category == null ? 'all categories' : q.category!.name;
    final how = q.mode == MatchMode.keyword
        ? 'containing'
        : 'close in meaning to';
    final what = q.text.isEmpty ? '' : ' $how “${q.text}”';
    return Container(
      color: Colors.white.withValues(alpha: 0.5),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$n ${n == 1 ? 'result' : 'results'} in $where$what',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.onChangeFilters != null)
            InkWell(
              onTap: widget.onChangeFilters,
              child: const Text(
                'Change filters',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(int i, RawInput q) {
    final selected = i == _selected;
    return InkWell(
      key: _keys[i],
      onTap: () => setState(() => _selected = i),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? BrandColors.accent1.withValues(alpha: 0.18) : null,
          border: Border(
            top: BorderSide(color: BrandColors.text.withValues(alpha: 0.15)),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _quoteText(q.text, expanded: selected),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _pill(_categoryName(q.categoryId)),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _origin(q),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: BrandColors.text.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              tooltip: 'Copy with attribution',
              icon: const Icon(Icons.copy_outlined, size: 18),
              onPressed: () => _copy(q),
            ),
            if (widget.onDelete != null)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () => _confirmDelete(q),
              ),
          ],
        ),
      ),
    );
  }

  /// Quote text with the keyword highlighted (keyword mode only).
  Widget _quoteText(String text, {required bool expanded}) {
    const style = TextStyle(fontSize: 15, height: 1.4);
    // Long quotes are clamped until selected, so the list stays scannable.
    final maxLines = expanded ? null : 2;
    final overflow = expanded ? TextOverflow.clip : TextOverflow.ellipsis;
    final query = widget.results.query;
    if (query.mode != MatchMode.keyword || query.text.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }
    final pattern = RegExp(RegExp.escape(query.text), caseSensitive: false);
    final spans = <TextSpan>[];
    var from = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > from) {
        spans.add(TextSpan(text: text.substring(from, m.start)));
      }
      spans.add(
        TextSpan(
          text: m[0],
          style: const TextStyle(backgroundColor: _highlight),
        ),
      );
      from = m.end;
    }
    if (from < text.length) spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  Widget _pill(String label, {bool filled = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: filled ? BrandColors.accent1 : null,
      border: Border.all(
        color: filled
            ? BrandColors.accent1
            : BrandColors.text.withValues(alpha: 0.3),
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: filled ? BrandColors.background : BrandColors.text,
        fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
  );

  Widget _footer() => Container(
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(color: BrandColors.text.withValues(alpha: 0.15)),
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
    child: const Row(
      children: [
        KeyBadge('↑'),
        SizedBox(width: 4),
        KeyBadge('↓'),
        SizedBox(width: 6),
        Text('move'),
        SizedBox(width: 20),
        KeyBadge('Enter'),
        SizedBox(width: 6),
        Text('copy with attribution'),
        SizedBox(width: 20),
        KeyBadge('Esc'),
        SizedBox(width: 6),
        Text('close'),
      ],
    ),
  );
}
