import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../core/key_badge.dart';
import '../core/app_dropdown.dart';
import '../data/category_store.dart';

enum MatchMode { keyword, meaning }

class SearchQuery {
  const SearchQuery({required this.text, this.category, required this.mode});

  final String text;

  /// null means "All".
  final Category? category;
  final MatchMode mode;
}

/// Search popup: query field, category chips, match toggle, submit.
class SearchBox extends StatefulWidget {
  const SearchBox({
    super.key,
    required this.categories,
    required this.onSearch,
    required this.onClose,
  });

  final List<Category> categories;
  final ValueChanged<SearchQuery> onSearch;
  final VoidCallback onClose;

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  // Shared by the category dropdown and match toggle so they line up.
  static const _controlWidth = 280.0;
  final _controller = TextEditingController();
  Category? _category;
  var _mode = MatchMode.meaning;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => widget.onSearch(
    SearchQuery(
      text: _controller.text.trim(),
      category: _category,
      mode: _mode,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: Material(
        color: BrandColors.background,
        shape: Border.all(color: BrandColors.text.withValues(alpha: 0.2)),
        child: DefaultTextStyle(
          style: const TextStyle(color: BrandColors.text, fontSize: 13),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _Label('CATEGORY'),
                              const SizedBox(height: 6),
                              AppDropdown<Category>(
                                items: widget.categories,
                                selected: _category,
                                labelOf: (c) => c.name,
                                nullLabel: 'All',
                                minWidth: _controlWidth,
                                onChanged: (c) => setState(() => _category = c),
                              ),
                            ],
                          ),
                          const SizedBox(width: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _Label('MATCH'),
                              const SizedBox(height: 6),
                              _modeToggle(),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Divider(
                height: 1,
                color: BrandColors.text.withValues(alpha: 0.15),
              ),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field() => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _controller,
          autofocus: true,
          onSubmitted: (_) => _submit(),
          style: const TextStyle(fontSize: 16, color: BrandColors.text),
          cursorColor: BrandColors.accent2,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: Icon(
              Icons.search,
              size: 20,
              color: BrandColors.text.withValues(alpha: 0.7),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(
                color: BrandColors.text.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(
                color: BrandColors.accent2,
                width: 2,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      const KeyBadge('Esc'),
    ],
  );

  Widget _modeToggle() => SizedBox(
    width: _controlWidth,
    height: AppDropdown.controlHeight,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: BrandColors.text.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final m in MatchMode.values)
              Expanded(
                child: _Segment(
                  label: m == MatchMode.keyword ? 'Keyword' : 'Meaning',
                  selected: m == _mode,
                  onTap: () => setState(() => _mode = m),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _footer() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Category and keyword both apply',
            style: TextStyle(color: BrandColors.text.withValues(alpha: 0.7)),
          ),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: BrandColors.accent1,
            foregroundColor: BrandColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Search', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(width: 10),
              Icon(Icons.keyboard_return, size: 16),
              SizedBox(width: 4),
              Text('Enter', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w600,
      color: BrandColors.text.withValues(alpha: 0.7),
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      alignment: Alignment.center,
      color: selected ? BrandColors.accent1 : null,
      child: Text(
        label,
        style: TextStyle(
          color: selected ? BrandColors.background : BrandColors.text,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
  );
}
