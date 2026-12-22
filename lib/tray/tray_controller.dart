import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

enum TrayView {
  menu,
  search,
  results,
  library,
  settings,
  capture,
  write,
  onboarding,
  update,
}

/// Owns the system tray icon and shows/hides the popup window under it.
class TrayController {
  // Fits every row incl. "Help" and the optional update row; the window
  // is transparent, so unused height is invisible.
  static const popupSize = Size(320, 487);
  static const searchSize = Size(660, 260);
  static const resultsSize = Size(660, 620);
  static const settingsSize = Size(760, 440);
  static const captureSize = Size(560, 400);
  static const updateSize = Size(400, 340);
  static const onboardingSize = Size(420, 640);

  final view = ValueNotifier(TrayView.menu);

  /// The text awaiting confirmation while [view] is [TrayView.capture].
  final captured = ValueNotifier('');

  late final Window _window;
  late final TrayIcon _trayIcon; // kept so it is not garbage collected

  Future<void> init() async {
    // ponytail: assumes the runner already created the window; on Windows a
    // hidden window may need Application.instance.getPrimaryWindow() instead.
    _window = WindowManager.instance.getCurrent()!;
    _window
      ..setFrameless(true)
      ..hasShadow = false
      ..backgroundColor = const Color(0x00000000).toNative()
      ..isVisibleInTaskbar = false
      ..isAlwaysOnTop = true
      ..isResizable = false
      ..setSize(popupSize.toNative(), false)
      ..hide();
    _window.addListener((event) {
      // Behave like a menu: dismiss when focus is lost.
      // Settings stays open so a key can be copied from another app.
      if (event is WindowBlurredEvent &&
          view.value != TrayView.settings &&
          view.value != TrayView.onboarding) {
        hide();
      }
    });

    _trayIcon = TrayIcon.create()!
      ..setVisible(true)
      ..icon = ImageAsset.fromAsset(
        Platform.isWindows
            ? 'assets/tray/tray_icon_light.ico'
            : 'assets/tray/tray_iconTemplate.png', // macOS tints Template icons
      )
      ..iconSize =
          (Platform.isWindows ? const Size.square(18) : const Size(30, 14))
              .toNative()
      ..setTooltip('Skimmer Buddy');
    _trayIcon.addListener((event) {
      if (event is TrayIconClickedEvent || event is TrayIconRightClickedEvent) {
        _toggle();
      }
    });
  }

  void hide() {
    _window
      ..hide()
      ..isAlwaysOnTop = true;
    // Reset so the next tray click opens the menu again.
    view.value = TrayView.menu;
    _window
      ..hasShadow = false
      ..setSize(popupSize.toNative(), false);
  }

  void showSearch() {
    view.value = TrayView.search;
    _window
      ..setSize(searchSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showResults() {
    view.value = TrayView.results;
    _window
      ..setSize(resultsSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showLibrary() {
    view.value = TrayView.library;
    _window
      ..setSize(resultsSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showCapture(String text) {
    captured.value = text;
    view.value = TrayView.capture;
    _window
      ..hasShadow =
          true // lifts the popup off whatever is behind it
      ..setSize(captureSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showWrite() {
    view.value = TrayView.write;
    _window
      ..hasShadow = true
      ..setSize(captureSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showOnboarding() {
    view.value = TrayView.onboarding;
    _window
      ..hasShadow = true
      ..isAlwaysOnTop =
          false // keeps System Settings usable on top of it
      ..setSize(onboardingSize.toNative(), false);
    // Docked at the tray so the OS permission dialog opening centre-screen
    // stays visible instead of being covered by this always-on-top window.
    if (!_moveNearTray(onboardingSize)) _window.center();
    _window
      ..show()
      ..focus();
  }

  void showUpdate() {
    view.value = TrayView.update;
    _window
      ..hasShadow = true
      ..setSize(updateSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  void showSettings() {
    view.value = TrayView.settings;
    _window
      ..setSize(settingsSize.toNative(), false)
      ..center()
      ..show()
      ..focus();
  }

  // The runner keeps the app alive with no windows, so exit explicitly.
  void quit() => exit(0);

  void _toggle() {
    if (_window.isVisible) return hide();
    _moveNearTray(popupSize);
    _window
      ..hasShadow =
          true // native shadow follows the rounded, opaque content
      ..show()
      ..focus();
  }

  /// Places a window of [size] under (macOS) or above (Windows) the tray icon.
  /// Returns false when the icon's position is unknown.
  bool _moveNearTray(Size size) {
    final bounds = _trayIcon.getBounds().toRect();
    if (bounds.isEmpty) return false;
    final x = (bounds.center.dx - size.width / 2).clamp(0.0, double.infinity);
    final y = Platform.isWindows
        ? bounds.top -
              size
                  .height // taskbar is at the bottom
        : bounds.bottom;
    _window.position = Offset(x, y).toNative();
    return true;
  }
}
