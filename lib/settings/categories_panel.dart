import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../data/category_store.dart';
import 'settings_widgets.dart';

/// Add, rename and delete categories. Every change is written straight to
/// the DB; there is no Save step.
class CategoriesPanel extends StatefulWidget {
  const CategoriesPanel({super.key, required this.store});

  final CategoryStore store;

  @override
  State<CategoriesPanel> createState() => _CategoriesPanelState();
}

class _CategoriesPanelState extends State<CategoriesPanel> {
  final _newName = TextEditingController();
  final _editName = TextEditingController();
  int? _editingId;
  String? _error;

  @override
  void dispose() {
    _newName.dispose();
    _editName.dispose();
    super.dispose();
  }

  /// Runs a store write, turning a duplicate name into an inline error.
  Future<bool> _run(Future<void> Function() op) async {
    try {
      await op();
      setState(() => _error = null);
      return true;
    } on CategoryExistsException {
      setState(() => _error = 'That category already exists');
      return false;
    }
  }

  Future<void> _add() async {
    final name = _newName.text.trim();
    if (name.isEmpty) return;
    if (await _run(() => widget.store.add(name))) _newName.clear();
  }

  Future<void> _saveEdit(int id) async {
    final name = _editName.text.trim();
    if (name.isEmpty) return;
    if (await _run(() => widget.store.rename(id, name))) {
      setState(() => _editingId = null);
    }
  }

  void _startEdit(Category c) => setState(() {
    _editingId = c.id;
    _editName.text = c.name;
    _error = null;
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsLabel('ADD CATEGORY'),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newName,
                onSubmitted: (_) => _add(),
                onChanged: (_) => setState(() => _error = null),
                style: const TextStyle(fontSize: 14, color: BrandColors.text),
                cursorColor: BrandColors.accent2,
                decoration: settingsInputDecoration(hint: 'e.g. Leadership'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _add,
              style: FilledButton.styleFrom(
                backgroundColor: BrandColors.accent1,
                foregroundColor: BrandColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 22,
          child: Text(
            _error ?? '',
            style: const TextStyle(
              color: BrandColors.accent2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SettingsLabel('CATEGORIES'),
        const SizedBox(height: 8),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: widget.store.categories,
            builder: (_, list, _) => SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final c in list) _chip(c)],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  /// Pill like the search chips, with rename and delete built in.
  Widget _chip(Category c) {
    final editing = _editingId == c.id;
    return Container(
      height: 32,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        border: Border.all(
          color: editing
              ? BrandColors.accent2
              : BrandColors.text.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (editing)
            SizedBox(
              width: 150,
              child: TextField(
                controller: _editName,
                autofocus: true,
                onSubmitted: (_) => _saveEdit(c.id),
                style: const TextStyle(fontSize: 13, color: BrandColors.text),
                cursorColor: BrandColors.accent2,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                ),
              ),
            )
          else
            Text(c.name, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          if (editing) ...[
            _iconButton(Icons.check, 'Save', () => _saveEdit(c.id)),
            _iconButton(
              Icons.close,
              'Cancel',
              () => setState(() => _editingId = null),
            ),
          ] else ...[
            _iconButton(Icons.edit_outlined, 'Rename', () => _startEdit(c)),
            _iconButton(
              Icons.close,
              'Delete',
              () => _run(() => widget.store.delete(c.id)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, String tooltip, VoidCallback onTap) =>
      InkResponse(
        onTap: onTap,
        radius: 14,
        child: Tooltip(
          message: tooltip,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Icon(
              icon,
              size: 14,
              color: BrandColors.text.withValues(alpha: 0.7),
            ),
          ),
        ),
      );
}
