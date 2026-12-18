import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    registerKeyChannel(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  /// Lets Dart press Cmd+C in the frontmost app. Needs Accessibility access.
  private func registerKeyChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "skimmer_buddy/keys", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "isAllowed":
        result(AXIsProcessTrusted())
      case "requestAccess":
        // Shows the system prompt that links to Accessibility settings.
        let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        result(AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary))
      case "sendCopy":
        let source = CGEventSource(stateID: .hidSystemState)
        for down in [true, false] {
          // 8 = the "C" key. Flags are set explicitly so the held hotkey
          // modifiers (Ctrl+Option) do not leak into the copy.
          let event = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: down)
          event?.flags = .maskCommand
          event?.post(tap: .cghidEventTap)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
