import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/hotkey_binding.dart';

/// Persists user-chosen shortcuts. Actions without a row use their default.
class HotkeyStore {
  HotkeyStore(this._db);

  final Database _db;

  Future<Map<HotkeyAction, HotkeyBinding>> load() async {
    final result = <HotkeyAction, HotkeyBinding>{};
    for (final r in await _db.query('hotkeys')) {
      final action = HotkeyAction.values.asNameMap()[r['action']];
      if (action == null) continue;
      final names = (r['modifiers'] as String).split(',');
      result[action] = HotkeyBinding(
        key: PhysicalKeyboardKey(r['key'] as int),
        modifiers: {
          for (final m in HotKeyModifier.values)
            if (names.contains(m.name)) m,
        },
        keyLabel: r['key_label'] as String,
      );
    }
    return result;
  }

  Future<void> save(HotkeyAction action, HotkeyBinding b) =>
      _db.insert('hotkeys', {
        'action': action.name,
        'key': b.key.usbHidUsage,
        'modifiers': b.modifiers.map((m) => m.name).join(','),
        'key_label': b.keyLabel,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
}
