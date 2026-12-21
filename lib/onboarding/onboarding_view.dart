import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../capture/copy_sender.dart';
import '../core/brand_colors.dart';

/// Small first-run guide. macOS needs the Accessibility permission so the
/// capture hotkey can press Cmd+C; Windows needs none, so it only gets tips.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key, required this.copy, required this.onDone});

  final CopySender copy;
  final VoidCallback onDone;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _isMac = Platform.isMacOS;
  Timer? _poll;
  var _granted = !Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    if (!_isMac) return;
    // The user grants access in System Settings, so re-check while open.
    _poll = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
    _refresh();
  }

  Future<void> _refresh() async {
    final ok = await widget.copy.isAllowed();
    if (!mounted || ok == _granted) return;
    setState(() => _granted = ok);
  }

  /// macOS can keep reporting "denied" to a process started before the grant.
  Future<void> _restart() async {
    // .../Skimmer.app/Contents/MacOS/Skimmer -> .../Skimmer.app
    final app = File(Platform.resolvedExecutable).parent.parent.parent.path;
    await Process.start('open', ['-n', app], mode: ProcessStartMode.detached);
    exit(0);
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = BrandColors.text.withValues(alpha: 0.65);
    return Material(
      color: BrandColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
        child: DefaultTextStyle(
          style: const TextStyle(color: BrandColors.text, fontSize: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset('assets/logo/skimmer_mark.png', height: 36),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Welcome to Skimmer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _isMac
                    ? 'Skimmer saves text you select in any app. macOS needs '
                          'your approval before it can copy the selection.'
                    : 'Skimmer saves text you select in any app. Windows '
                          'needs no permission, just two quick tips.',
                style: TextStyle(fontSize: 13, height: 1.4, color: muted),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...(_isMac ? _macSteps(muted) : _windowsTips(muted)),
                      const SizedBox(height: 10),
                      ..._usageSteps(muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: BrandColors.accent1,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: widget.onDone,
                  child: Text(_granted ? 'Get started' : 'Do this later'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _macSteps(Color muted) => [
    _Step(
      icon: _granted ? Icons.check_rounded : Icons.accessibility_new,
      color: _granted ? Colors.green.shade700 : BrandColors.accent1,
      title: 'Accessibility',
      body: _granted
          ? 'Granted. You are all set.'
          : 'Turn on Skimmer Buddy under System Settings → Privacy & '
                'Security → Accessibility. This turns green once granted.',
      muted: muted,
      action: _granted
          ? null
          : Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: widget.copy.requestAccess,
                  child: const Text('Open settings'),
                ),
                TextButton(
                  onPressed: _restart,
                  child: const Text('Not working? Restart'),
                ),
              ],
            ),
    ),
  ];

  List<Widget> _usageSteps(Color muted) {
    final mod = _isMac ? 'Ctrl + Option' : 'Ctrl + Alt';
    return [
      _Step(
        icon: Icons.category_outlined,
        color: BrandColors.accent1,
        title: '1. Add a category',
        body:
            '10 starter categories are included. Add your own, or rename and '
            'delete them, from the tray menu → Settings → Categories.',
        muted: muted,
      ),
      const SizedBox(height: 10),
      _Step(
        icon: Icons.edit_note,
        color: BrandColors.accent1,
        title: '2. Add a note',
        body:
            'Select text in any app, then press the save shortcut. '
            'Skimmer files it under a category for you.',
        muted: muted,
        action: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [_Keys('$mod + S')],
        ),
      ),
      const SizedBox(height: 10),
      _Step(
        icon: Icons.search,
        color: BrandColors.accent1,
        title: '3. Search',
        body:
            'Press the search shortcut. Pick a category, type an exact '
            'keyword, or describe the idea to search by meaning. '
            'Browse everything via tray menu → Open library.',
        muted: muted,
        action: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [_Keys('$mod + F')],
        ),
      ),
    ];
  }

  List<Widget> _windowsTips(Color muted) => [
    _Step(
      icon: Icons.admin_panel_settings_outlined,
      color: BrandColors.accent1,
      title: 'Elevated apps',
      body:
          'Windows blocks copying from apps running as Administrator. '
          'Run them normally, or paste from the clipboard via the tray menu.',
      muted: muted,
    ),
    const SizedBox(height: 10),
    _Step(
      icon: Icons.keyboard_outlined,
      color: BrandColors.accent1,
      title: 'Hotkeys',
      body: 'Select text, then use these shortcuts:',
      muted: muted,
      action: const Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Keys('Ctrl + Alt + S'),
          Text('save', style: TextStyle(fontSize: 12)),
          SizedBox(width: 6),
          _Keys('Ctrl + Alt + F'),
          Text('search', style: TextStyle(fontSize: 12)),
        ],
      ),
    ),
  ];
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.muted,
    this.action,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final Color muted;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: BrandColors.text.withValues(alpha: 0.08)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(
                body,
                style: TextStyle(fontSize: 12.5, height: 1.4, color: muted),
              ),
              if (action != null) ...[const SizedBox(height: 8), action!],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Keycap-style chip for a keyboard shortcut.
class _Keys extends StatelessWidget {
  const _Keys(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: BrandColors.background,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: BrandColors.text.withValues(alpha: 0.2)),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
