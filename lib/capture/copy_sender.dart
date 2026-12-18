import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';

/// Presses the OS "copy" shortcut in whichever app has focus.
abstract interface class CopySender {
  /// False if the OS blocks key simulation (macOS Accessibility permission).
  Future<bool> isAllowed();
  Future<void> requestAccess();
  Future<void> sendCopy();

  factory CopySender() =>
      Platform.isMacOS ? _MacCopySender() : _WindowsCopySender();
}

/// Talks to the Swift handler in macos/Runner/MainFlutterWindow.swift.
class _MacCopySender implements CopySender {
  static const _channel = MethodChannel('skimmer_buddy/keys');

  @override
  Future<bool> isAllowed() async =>
      await _channel.invokeMethod<bool>('isAllowed') ?? false;

  @override
  Future<void> requestAccess() => _channel.invokeMethod('requestAccess');

  @override
  Future<void> sendCopy() => _channel.invokeMethod('sendCopy');
}

/// Calls user32 `keybd_event` directly: no plugin, no native build step.
class _WindowsCopySender implements CopySender {
  static const _vkControl = 0x11, _vkMenu = 0x12, _vkShift = 0x10, _vkC = 0x43;
  static const _keyUp = 0x2;

  late final void Function(int, int, int, int) _keybd =
      DynamicLibrary.open('user32.dll').lookupFunction<
        Void Function(Uint8, Uint8, Uint32, UintPtr),
        void Function(int, int, int, int)
      >('keybd_event');

  @override
  Future<bool> isAllowed() async => true;

  @override
  Future<void> requestAccess() async {}

  @override
  Future<void> sendCopy() async {
    // The hotkey's Alt/Shift may still be held; release them so the target
    // app sees a plain Ctrl+C.
    _keybd(_vkMenu, 0, _keyUp, 0);
    _keybd(_vkShift, 0, _keyUp, 0);
    _keybd(_vkControl, 0, 0, 0);
    _keybd(_vkC, 0, 0, 0);
    _keybd(_vkC, 0, _keyUp, 0);
    _keybd(_vkControl, 0, _keyUp, 0);
  }
}
