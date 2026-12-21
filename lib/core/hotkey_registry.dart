import 'package:flutter/foundation.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

import '../data/hotkey_store.dart';
import 'hotkey_binding.dart';

/// Owns the app's global hotkeys: registers them at startup and re-registers
/// when the user picks a new shortcut. UI listens to [bindings].
class HotkeyRegistry {
  HotkeyRegistry({required this.store, required this.handlers});

  final HotkeyStore store;
  final Map<HotkeyAction, VoidCallback> handlers;
  final bindings = ValueNotifier<Map<HotkeyAction, HotkeyBinding>>({});

  Future<void> init() async {
    final saved = await store.load();
    bindings.value = {
      for (final a in HotkeyAction.values) a: saved[a] ?? a.defaultBinding,
    };
    await resume();
  }

  var _paused = false;

  /// Unregisters every hotkey so the OS stops swallowing the keys, e.g. while
  /// the user records a new shortcut. Undo with [resume].
  Future<void> pause() async {
    _paused = true;
    await hotKeyManager.unregisterAll();
  }

  /// Registers the current bindings (also clears leftovers after hot restart).
  Future<void> resume() async {
    await hotKeyManager.unregisterAll();
    for (final e in bindings.value.entries) {
      await _register(e.key, e.value);
    }
    _paused = false;
  }

  Future<void> _register(HotkeyAction a, HotkeyBinding b) =>
      hotKeyManager.register(
        b.toHotKey(),
        keyDownHandler: (_) {
          debugPrint('[hotkey] ${a.name} pressed');
          handlers[a]!();
        },
      );

  /// Switches [action] to [next]. Returns an error message, or null on success.
  Future<String?> rebind(HotkeyAction action, HotkeyBinding next) async {
    if (_paused) await resume(); // so [old] is registered when swapped out
    final current = bindings.value;
    final old = current[action]!;
    if (old.sameAs(next)) return null;
    for (final e in current.entries) {
      if (e.key != action && e.value.sameAs(next)) {
        return 'Already used by “${e.key.title}”';
      }
    }
    try {
      await hotKeyManager.unregister(old.toHotKey());
      await _register(action, next);
    } on Object {
      await _register(action, old); // keep what worked before
      return 'That shortcut is not available. Try another.';
    }
    await store.save(action, next);
    bindings.value = {...current, action: next};
    return null;
  }
}
