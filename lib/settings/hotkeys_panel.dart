import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../core/hotkey_binding.dart';
import '../core/hotkey_registry.dart';
import 'settings_widgets.dart';

/// Pick a new global shortcut for each action: press "Change", then the keys.
class HotkeysPanel extends StatefulWidget {
  const HotkeysPanel({super.key, required this.registry});

  final HotkeyRegistry registry;

  @override
  State<HotkeysPanel> createState() => _HotkeysPanelState();
}

class _HotkeysPanelState extends State<HotkeysPanel> {
  static final _modifierKeys = {
    PhysicalKeyboardKey.controlLeft,
    PhysicalKeyboardKey.controlRight,
    PhysicalKeyboardKey.altLeft,
    PhysicalKeyboardKey.altRight,
    PhysicalKeyboardKey.shiftLeft,
    PhysicalKeyboardKey.shiftRight,
    PhysicalKeyboardKey.metaLeft,
    PhysicalKeyboardKey.metaRight,
    PhysicalKeyboardKey.fn,
    PhysicalKeyboardKey.capsLock,
  };

  HotkeyAction? _recording;
  String? _error;

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    final action = _recording;
    if (action == null || e is! KeyDownEvent) return KeyEventResult.handled;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      _stopRecording();
      return KeyEventResult.handled;
    }
    if (_modifierKeys.contains(e.physicalKey)) return KeyEventResult.handled;
    final kb = HardwareKeyboard.instance;
    final modifiers = {
      if (kb.isControlPressed) HotKeyModifier.control,
      if (kb.isAltPressed) HotKeyModifier.alt,
      if (kb.isShiftPressed) HotKeyModifier.shift,
      if (kb.isMetaPressed) HotKeyModifier.meta,
    };
    if (modifiers.isEmpty) {
      setState(() => _error = 'Include at least one of Ctrl, Alt, Shift, Cmd');
      return KeyEventResult.handled;
    }
    final label = e.logicalKey.keyLabel.isEmpty
        ? (e.physicalKey.debugName ?? '?')
        : e.logicalKey.keyLabel.toUpperCase();
    _apply(
      action,
      HotkeyBinding(key: e.physicalKey, modifiers: modifiers, keyLabel: label),
    );
    return KeyEventResult.handled;
  }

  void _stopRecording() {
    setState(() => _recording = null);
    widget.registry.resume();
  }

  @override
  void dispose() {
    // Leaving mid-recording must not leave the app without hotkeys.
    if (_recording != null) widget.registry.resume();
    super.dispose();
  }

  Future<void> _apply(HotkeyAction action, HotkeyBinding b) async {
    final error = await widget.registry.rebind(action, b);
    if (!mounted) return;
    if (error != null) widget.registry.pause(); // still recording: retry
    setState(() {
      _error = error;
      if (error == null) _recording = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.registry.bindings,
      builder: (_, bindings, _) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final a in HotkeyAction.values)
            if (bindings[a] != null) _row(a, bindings[a]!),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Color(0xFFB3261E))),
        ],
      ),
    );
  }

  Widget _row(HotkeyAction a, HotkeyBinding b) {
    final recording = _recording == a;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(child: SettingsLabel(a.title.toUpperCase())),
          Focus(
            autofocus: recording,
            onKeyEvent: recording ? _onKey : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: recording
                      ? BrandColors.accent2
                      : BrandColors.text.withValues(alpha: 0.3),
                  width: recording ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                recording ? 'Press new shortcut…' : b.label(),
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: BrandColors.text,
              side: BorderSide(color: BrandColors.text.withValues(alpha: 0.3)),
              shape: const StadiumBorder(),
            ),
            onPressed: () {
              if (recording) return _stopRecording();
              widget.registry.pause();
              setState(() {
                _error = null;
                _recording = a;
              });
            },
            child: Text(recording ? 'Cancel' : 'Change'),
          ),
        ],
      ),
    );
  }
}
