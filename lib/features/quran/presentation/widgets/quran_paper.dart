import 'package:material_ui/material_ui.dart';

// The order matches the saved reading preference in both reader modes.
List<({String label, Color color})> quranPaperOptions(ColorScheme colors) {
  return colors.brightness == Brightness.dark
      ? [
          (label: 'خلفية التطبيق', color: colors.surfaceContainerLow),
          (label: 'أسود ليلي', color: Colors.black),
          (label: 'سيبيا داكن', color: const Color(0xFF2C241B)),
          (label: 'أزرق داكن', color: const Color(0xFF111A22)),
        ]
      : [
          (label: 'خلفية التطبيق', color: colors.surfaceContainerLow),
          (label: 'أبيض ناصع', color: Colors.white),
          (label: 'رمادي مريح', color: const Color(0xFFF5F5F5)),
          (label: 'كريمي فاتح', color: const Color(0xFFFAF6EE)),
        ];
}

Color quranPaperColor(ColorScheme colors, int index) {
  final options = quranPaperOptions(colors);
  return options[index.clamp(0, options.length - 1)].color;
}
