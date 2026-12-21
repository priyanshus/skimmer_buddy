import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

/// Branded dialog. With [cancelLabel] it asks (returns true only on confirm);
/// without it, it just informs and returns true on dismiss.
Future<bool> showAppDialog(
  BuildContext context, {
  required String title,
  required Widget content,
  String confirmLabel = 'OK',
  String? cancelLabel,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: BrandColors.text.withValues(alpha: 0.35),
    builder: (ctx) => Dialog(
      backgroundColor: BrandColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: BrandColors.text.withValues(alpha: 0.2)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
          child: DefaultTextStyle(
            style: const TextStyle(
              color: BrandColors.text,
              fontSize: 13,
              height: 1.4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                content,
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (cancelLabel != null) ...[
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: BrandColors.text,
                        ),
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(cancelLabel),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: BrandColors.accent1,
                        foregroundColor: BrandColors.background,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(confirmLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return ok ?? false;
}
