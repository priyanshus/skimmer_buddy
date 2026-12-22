import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

/// A global shortcut: one key plus at least one modifier.
class HotkeyBinding {
  const HotkeyBinding({
    required this.key,
    required this.modifiers,
    required this.keyLabel,
  });

  /// Ctrl + Option/Alt + [letter], the app's default style of shortcut.
  factory HotkeyBinding.ctrlAlt(PhysicalKeyboardKey key, String letter) =>
      HotkeyBinding(
        key: key,
        modifiers: const {HotKeyModifier.control, HotKeyModifier.alt},
        keyLabel: letter,
      );

  final PhysicalKeyboardKey key;
  final Set<HotKeyModifier> modifiers;
  final String keyLabel;

  HotKey toHotKey() => HotKey(
    key: key,
    modifiers: modifiers.toList(),
    scope: HotKeyScope.system,
  );

  bool sameAs(HotkeyBinding o) =>
      key == o.key && setEquals(modifiers, o.modifiers);

  /// "⌃ ⌥ S" on Mac, "Ctrl + Alt + S" elsewhere.
  String label({bool? mac}) {
    final isMac = mac ?? Platform.isMacOS;
    const mods = [
      (HotKeyModifier.control, '⌃', 'Ctrl'),
      (HotKeyModifier.alt, '⌥', 'Alt'),
      (HotKeyModifier.shift, '⇧', 'Shift'),
      (HotKeyModifier.meta, '⌘', 'Win'),
    ];
    final parts = [
      for (final (m, symbol, name) in mods)
        if (modifiers.contains(m)) isMac ? symbol : name,
      keyLabel,
    ];
    return parts.join(isMac ? ' ' : ' + ');
  }
}

/// What a global hotkey does, plus its out-of-the-box shortcut.
enum HotkeyAction {
  capture('Capture selection', 'S', PhysicalKeyboardKey.keyS),
  write('Write', 'W', PhysicalKeyboardKey.keyW),
  search('Search', 'F', PhysicalKeyboardKey.keyF),
  library('Open library', 'L', PhysicalKeyboardKey.keyL);

  const HotkeyAction(this.title, this._letter, this._key);

  final String title;
  final String _letter;
  final PhysicalKeyboardKey _key;

  HotkeyBinding get defaultBinding => HotkeyBinding.ctrlAlt(_key, _letter);
}
