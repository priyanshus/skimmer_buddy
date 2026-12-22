import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../core/hotkey_registry.dart';
import '../data/category_store.dart';
import '../llm/llm_config.dart';
import 'categories_panel.dart';
import 'hotkeys_panel.dart';
import 'llm_settings_panel.dart';

enum _Section {
  llm(
    'Decision LLM',
    Icons.psychology_outlined,
    'The model that reads each captured text and picks its category. '
        'Point it at a local server (e.g. Ollama) or any compatible API.',
  ),
  categories(
    'Categories',
    Icons.label_outline,
    'The folders your saved texts are filed under. Add, rename or remove them '
        'any time; you can also pick one by hand when saving.',
  ),
  hotkeys(
    'Hotkeys',
    Icons.keyboard_outlined,
    'Global shortcuts that work in any app. Click Change, then press the '
        'new keys (include Ctrl, Alt, Shift or Cmd). Esc cancels.',
  );

  const _Section(this.title, this.icon, this.blurb);

  final String title;
  final IconData icon;
  final String blurb;
}

/// Settings popup: section list on the left, selected section on the right.
class SettingsView extends StatefulWidget {
  const SettingsView({
    super.key,
    required this.llmStore,
    required this.categoryStore,
    required this.hotkeys,
    required this.onClose,
  });

  final LlmConfigStore llmStore;
  final CategoryStore categoryStore;
  final HotkeyRegistry hotkeys;
  final VoidCallback onClose;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  // ponytail: Decision LLM hidden for now; add _Section.llm back to enable it.
  static const _visible = [_Section.categories, _Section.hotkeys];

  var _section = _visible.first;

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
              _header(),
              Expanded(
                child: Row(
                  children: [
                    _sidebar(),
                    VerticalDivider(
                      width: 1,
                      color: BrandColors.text.withValues(alpha: 0.15),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                            child: Text(
                              _section.blurb,
                              style: TextStyle(
                                fontSize: 12,
                                color: BrandColors.text.withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                          Expanded(
                            child: switch (_section) {
                              _Section.llm => LlmSettingsPanel(
                                store: widget.llmStore,
                                onClose: widget.onClose,
                              ),
                              _Section.categories => CategoriesPanel(
                                store: widget.categoryStore,
                              ),
                              _Section.hotkeys => HotkeysPanel(
                                registry: widget.hotkeys,
                              ),
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Container(
    width: double.infinity,
    color: BrandColors.accent1,
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _section.title,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, size: 18),
          tooltip: 'Close (Esc)',
          color: Colors.white,
          onPressed: widget.onClose,
        ),
      ],
    ),
  );

  Widget _sidebar() => SizedBox(
    width: 190,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          for (final s in _visible)
            InkWell(
              onTap: () => setState(() => _section = s),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                color: s == _section ? BrandColors.accent1 : null,
                child: Row(
                  children: [
                    Icon(
                      s.icon,
                      size: 18,
                      color: s == _section
                          ? BrandColors.background
                          : BrandColors.text,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.title,
                      style: TextStyle(
                        color: s == _section
                            ? BrandColors.background
                            : BrandColors.text,
                        fontWeight: s == _section
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
