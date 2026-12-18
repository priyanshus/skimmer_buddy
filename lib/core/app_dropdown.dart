import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

/// App-styled dropdown for any list of [T].
///
/// Pass [nullLabel] to add a first entry that means "nothing selected" and
/// reports `null` to [onChanged] (e.g. "All"). Without it, [onChanged] is only
/// ever called with an item. [selected] is matched with `==`.
class AppDropdown<T extends Object> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.nullLabel,
    this.minWidth = 240,
  });

  final List<T> items;
  final T? selected;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onChanged;
  final String? nullLabel;
  final double minWidth;

  /// Trigger height; other controls beside it should use the same value.
  static const controlHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    // The popup works on indexes: PopupMenuButton treats a null value as
    // "dismissed", and indexes need no id on [T].
    final entries = <T?>[if (nullLabel != null) null, ...items];
    final selectedIndex = entries.indexOf(selected);
    String label(T? e) => e == null ? nullLabel! : labelOf(e);
    return PopupMenuButton<int>(
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 4),
      color: BrandColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: BrandColors.text.withValues(alpha: 0.2)),
      ),
      constraints: BoxConstraints(
        minWidth: minWidth,
        maxWidth: minWidth,
        maxHeight: 112,
      ),
      onSelected: (i) => onChanged(entries[i]),
      itemBuilder: (_) => [
        for (var i = 0; i < entries.length; i++)
          _item(i, label(entries[i]), i == selectedIndex),
      ],
      child: Container(
        width: minWidth, // fixed so the arrow sits at the right edge
        height: controlHeight,
        padding: const EdgeInsets.fromLTRB(14, 0, 8, 0),
        decoration: BoxDecoration(
          border: Border.all(color: BrandColors.text.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedIndex < 0 ? '' : label(entries[selectedIndex]),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: BrandColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 20,
              color: BrandColors.text,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<int> _item(int value, String label, bool selected) =>
      PopupMenuItem<int>(
        value: value,
        height: 38,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: BrandColors.text,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 18, color: BrandColors.accent1),
          ],
        ),
      );
}
