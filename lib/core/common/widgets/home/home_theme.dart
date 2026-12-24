import 'package:material_ui/material_ui.dart';

/// A page-local palette drawn from the blue prayer artwork and its cream moon.
ThemeData homeTheme(ThemeData base) {
  final dark = base.brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF286D94),
        brightness: base.brightness,
      ).copyWith(
        primary: dark ? const Color(0xFF9CD2ED) : const Color(0xFF245E80),
        onPrimary: dark ? const Color(0xFF102E46) : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF21465E)
            : const Color(0xFFDCEEF6),
        onPrimaryContainer: dark
            ? const Color(0xFFE0F2FC)
            : const Color(0xFF102E46),
        secondary: dark ? const Color(0xFFEBD59B) : const Color(0xFF796027),
        secondaryContainer: dark
            ? const Color(0xFF443C29)
            : const Color(0xFFFFF3CE),
        onSecondaryContainer: dark
            ? const Color(0xFFFFF3CE)
            : const Color(0xFF55421D),
        tertiaryContainer: dark
            ? const Color(0xFF21465E)
            : const Color(0xFFDCEEF6),
        onTertiaryContainer: dark
            ? const Color(0xFFE0F2FC)
            : const Color(0xFF102E46),
        surface: dark ? const Color(0xFF142D3E) : const Color(0xFFFAFDFF),
        onSurface: dark ? const Color(0xFFE5F0F6) : const Color(0xFF102E46),
        onSurfaceVariant: dark
            ? const Color(0xFFB2C7D3)
            : const Color(0xFF506B7C),
        outlineVariant: dark
            ? const Color(0xFF304B5D)
            : const Color(0xFFD3E3EC),
      );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF0C202F)
        : const Color(0xFFF0F6FA),
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    iconTheme: base.iconTheme.copyWith(color: scheme.primary),
  );
}
