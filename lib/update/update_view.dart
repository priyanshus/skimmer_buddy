import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import 'update_checker.dart';

/// Small "new version" popup: version, release notes, and three clear choices.
class UpdateView extends StatelessWidget {
  const UpdateView({
    super.key,
    required this.info,
    required this.currentVersion,
    required this.onDownload,
    required this.onLater,
    required this.onSkip,
  });

  final UpdateInfo info;
  final String currentVersion;
  final VoidCallback onDownload;
  final VoidCallback onLater;
  final VoidCallback onSkip;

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
                'Version ${info.version} is out. You have $currentVersion.',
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
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton(
                    onPressed: onSkip,
                    child: const Text('Skip this version'),
                  ),
                  const Spacer(),
                  TextButton(onPressed: onLater, child: const Text('Later')),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: BrandColors.accent1,
                    ),
                    onPressed: onDownload,
                    child: const Text('Download'),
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
