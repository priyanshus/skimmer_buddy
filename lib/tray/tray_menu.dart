import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';

/// Data for one clickable row. Keeps the view free of behaviour (DIP).
class TrayMenuItem {
  const TrayMenuItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.shortcut,
  });

  final String label;
  final IconData? icon;
  final String? shortcut;
  final VoidCallback onTap;
}

/// Tray popup: header, then groups of items separated by dividers.
class TrayMenu extends StatelessWidget {
  const TrayMenu({
    super.key,
    required this.status,
    required this.groups,
    this.footer,
    this.updateChip,
    this.busy = false,
  });

  final String status;
  final List<List<TrayMenuItem>> groups;
  final String? footer;

  /// Bottom call-to-action chip; null hides it.
  final TrayMenuItem? updateChip;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandColors.background,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
        side: BorderSide(color: BrandColors.background.withValues(alpha: 0.2)),
      ),

      child: DefaultTextStyle(
        style: const TextStyle(color: BrandColors.text, fontSize: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(status: status, busy: busy),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, item) in groups.expand((g) => g).indexed) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: BrandColors.text.withValues(alpha: 0.08),
                      ),
                    _Row(item: item),
                  ],
                ],
              ),
            ),
            if (updateChip case final chip?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Material(
                  color: BrandColors.accent2,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: chip.onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(chip.icon, size: 16, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            chip.label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (footer != null)
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: BrandColors.text.withValues(alpha: 0.55),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BrandColors.text.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            footer!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Made with '),
                            // Icon, not an emoji: emoji glyphs skew centering.
                            Icon(
                              Icons.favorite,
                              size: 12,
                              color: BrandColors.accent2,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Logo centred on top, with the quote count as a chip beneath it.
class _Header extends StatelessWidget {
  const _Header({required this.status, required this.busy});

  final String status;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          Image.asset('assets/logo/skimmer_mark.png', height: 44),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: BrandColors.accent1,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy) ...[
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: BrandColors.background,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  status,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: BrandColors.background,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item});

  final TrayMenuItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      hoverColor: BrandColors.accent1.withValues(alpha: 0.15),
      child: SizedBox(
        height: 32,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: item.icon == null
                    ? null
                    : Icon(item.icon, size: 16, color: BrandColors.accent1),
              ),
              Expanded(child: Text(item.label)),
              if (item.shortcut != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: BrandColors.text.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.shortcut!,
                    style: TextStyle(
                      fontSize: 12,
                      color: BrandColors.text.withValues(alpha: 0.7),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
