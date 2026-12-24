import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import 'update_checker.dart';

/// Small "new version" popup: version, release notes, and three clear choices.
class UpdateView extends StatefulWidget {
  const UpdateView({
    super.key,
    required this.info,
    required this.currentVersion,
    required this.onInstall,
    required this.onLater,
    required this.onSkip,
  });

  final UpdateInfo info;
  final String currentVersion;
  final Future<void> Function(void Function(double) onProgress) onInstall;
  final VoidCallback onLater;
  final VoidCallback onSkip;

  @override
  State<UpdateView> createState() => _UpdateViewState();
}

class _UpdateViewState extends State<UpdateView> {
  var _busy = false;
  double _progress = 0;

  UpdateInfo get info => widget.info;

  @override
  Widget build(BuildContext context) {
    final muted = BrandColors.text.withValues(alpha: 0.65);
    return Material(
      color: BrandColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle(
          style: const TextStyle(color: BrandColors.text, fontSize: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.system_update_alt,
                    color: BrandColors.accent1,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Update available',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Version ${info.version} is out. You have ${widget.currentVersion}.',
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 12),
              Text("What's new", style: TextStyle(fontSize: 12, color: muted)),
              const SizedBox(height: 4),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      info.notes.isEmpty
                          ? 'Bug fixes and improvements.'
                          : info.notes,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  // Unknown size (0) shows an indeterminate bar.
                  value: _progress > 0 && _progress < 1 ? _progress : null,
                  color: BrandColors.accent1,
                ),
                const SizedBox(height: 6),
                Text(
                  _progress < 1
                      ? 'Downloading… ${(_progress * 100).round()}%'
                      : 'Installing… Skimmer will restart in a moment.',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton(
                    onPressed: _busy ? null : widget.onSkip,
                    child: const Text('Skip this version'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _busy ? null : widget.onLater,
                    child: const Text('Later'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: BrandColors.accent1,
                    ),
                    onPressed: _busy
                        ? null
                        : () async {
                            setState(() {
                              _busy = true;
                              _progress = 0;
                            });
                            await widget.onInstall((v) {
                              if (mounted) setState(() => _progress = v);
                            });
                            if (mounted) setState(() => _busy = false);
                          },
                    child: Text(_busy ? 'Updating…' : 'Update & restart'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
