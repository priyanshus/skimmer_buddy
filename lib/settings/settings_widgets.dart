import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';

InputDecoration settingsInputDecoration({String? hint}) => InputDecoration(
  isDense: true,
  hintText: hint,
  hintStyle: TextStyle(color: BrandColors.text.withValues(alpha: 0.4)),
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: BorderSide(color: BrandColors.text.withValues(alpha: 0.3)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: const BorderSide(color: BrandColors.accent2, width: 2),
  ),
);

/// Small uppercase caption above a field or section.
class SettingsLabel extends StatelessWidget {
  const SettingsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w600,
      color: BrandColors.text.withValues(alpha: 0.7),
    ),
  );
}

/// Labelled text field.
class SettingsField extends StatelessWidget {
  const SettingsField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsLabel(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          onChanged: (_) => onChanged?.call(),
          style: const TextStyle(fontSize: 14, color: BrandColors.text),
          cursorColor: BrandColors.accent2,
          decoration: settingsInputDecoration(hint: hint),
        ),
      ],
    ),
  );
}
