import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

/// Global hotkey (Ctrl+Option+F on Mac, Ctrl+Alt+F on Windows) that opens
/// search. Register after CaptureHotkey, which clears old registrations.
class SearchHotkey {
  SearchHotkey({required this.onPressed});

  final void Function() onPressed;

  Future<void> init() => hotKeyManager.register(
    HotKey(
      key: PhysicalKeyboardKey.keyF,
      modifiers: [HotKeyModifier.control, HotKeyModifier.alt],
      scope: HotKeyScope.system,
    ),
    keyDownHandler: (_) {
      debugPrint('[search] hotkey pressed');
      onPressed();
    },
  );
}
