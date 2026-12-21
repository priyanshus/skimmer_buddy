import 'package:flutter/foundation.dart';

import 'copy_sender.dart';
import 'selection_reader.dart';

/// Capture hotkey handler (registered by HotkeyRegistry). On press it reads
/// the selection and calls [onCaptured] only if something is selected.
class CaptureHotkey {
  CaptureHotkey({
    required this.copy,
    required this.reader,
    required this.onCaptured,
  });

  final CopySender copy;
  final SelectionReader reader;
  final void Function(String text) onCaptured;
  var _busy = false;

  Future<void> onPressed() async {
    debugPrint('[capture] hotkey pressed');
    if (_busy) return;
    _busy = true;
    try {
      // ponytail: fixed wait for the user to let go of the hotkey (Windows
      // reports key-down only); poll key state if it proves too short.
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final allowed = await copy.isAllowed();
      debugPrint('[capture] key simulation allowed: $allowed');
      if (!allowed) {
        await copy.requestAccess();
        return;
      }
      final text = await reader.read();
      debugPrint(
        '[capture] selection: ${text == null ? 'none' : '${text.length} chars'}',
      );
      if (text != null) onCaptured(text);
    } finally {
      _busy = false;
    }
  }
}
