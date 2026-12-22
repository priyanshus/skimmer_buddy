import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../core/key_badge.dart';
import '../core/pill_chip.dart';
import '../data/category_store.dart';
import '../settings/settings_widgets.dart';

/// Confirmation shown after the capture hotkey: the quote, a category picker,
/// Save and Cancel.
class CapturePopup extends StatefulWidget {
  const CapturePopup({
    super.key,
    required this.text,
    required this.categories,
    required this.onSave,
    required this.onCancel,
    this.editable = false,
  });

  /// When true the quote card is a text field and the user types the quote.
  final bool editable;

  final String text;
  final List<Category> categories;
  final void Function(Category category, String text) onSave;
  final VoidCallback onCancel;

  @override
  State<CapturePopup> createState() => _CapturePopupState();
}

class _CapturePopupState extends State<CapturePopup> {
  static const _maxChars = 120;

  Category? _selected;
  late final _controller = TextEditingController(text: widget.text);

  String get _text => widget.editable ? _controller.text.trim() : widget.text;
  bool get _canSave => _selected != null && _text.isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CapturePopup old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _selected = null; // new capture, fresh pick
  }

  /// Quote card: accent bar, large text, cut to [_maxChars] for quick reading.
  /// Only the preview is shortened; the full text is what gets saved.
  Widget _quote(Color muted) {
    if (widget.editable) return _editor(muted);
    final chars = widget.text.characters;
    final cut = chars.length > _maxChars;
    final preview = cut
        ? '${chars.take(_maxChars).toString().trimRight()}…'
        : widget.text;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border(left: BorderSide(color: BrandColors.accent1, width: 5)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                preview,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          if (cut)
            Text(
              'Preview of ${chars.length} characters. The full text is saved.',
              style: TextStyle(fontSize: 11, color: muted),
            ),
        ],
      ),
    );
  }

  /// Same card as [_quote], but typeable.
  Widget _editor(Color muted) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(6),
      border: Border(left: BorderSide(color: BrandColors.accent1, width: 5)),
    ),
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
    child: TextField(
      controller: _controller,
      autofocus: true,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      onChanged: (_) => setState(() {}),
      cursorColor: BrandColors.accent1,
      style: const TextStyle(
        fontSize: 18,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: BrandColors.text,
      ),
      decoration: InputDecoration.collapsed(
        hintText: 'Type or paste your text…',
        hintStyle: TextStyle(color: muted),
      ),
    ),
  );

  Widget _header(Color muted) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: BrandColors.accent1,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.format_quote_rounded,
          size: 20,
          color: BrandColors.background,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.editable ? 'Write' : 'Worth keeping?',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              widget.editable
                  ? 'Type it, then file it under a category'
                  : 'File this text under a category',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
      ),
      const KeyBadge('Esc'),
    ],
  );

  Widget _footer(Color muted) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            _selected == null
                ? 'Pick a category to save'
                : 'Will be saved to ${_selected!.name}',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted),
          ),
        ),
        TextButton(
          onPressed: widget.onCancel,
          child: Text('Cancel', style: TextStyle(color: muted)),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _canSave ? () => widget.onSave(_selected!, _text) : null,
          style: FilledButton.styleFrom(
            backgroundColor: BrandColors.accent1,
            foregroundColor: BrandColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
              // Enter types a newline while editing, so no shortcut hint.
              if (!widget.editable) ...const [
                SizedBox(width: 10),
                Icon(Icons.keyboard_return, size: 16),
                SizedBox(width: 4),
                Text('Enter', style: TextStyle(fontSize: 12)),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final muted = BrandColors.text.withValues(alpha: 0.7);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onCancel,
        if (!widget.editable)
          const SingleActivator(LogicalKeyboardKey.enter): () {
            if (_canSave) widget.onSave(_selected!, _text);
          },
      },
      child: Focus(
        autofocus: !widget.editable,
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
                        _header(muted),
                        const SizedBox(height: 14),
                        Expanded(child: _quote(muted)),
                        const SizedBox(height: 14),
                        const SettingsLabel('CATEGORY'),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in widget.categories)
                              PillChip(
                                label: c.name,
                                selected: c.id == _selected?.id,
                                showCheck: true,
                                onTap: () => setState(() => _selected = c),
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
                _footer(muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
