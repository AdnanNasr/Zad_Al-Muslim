import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  // Brand colors

  static const brandBlue = Color(0xFF1F4E8C);
  static const brandBlueLight = Color(0xFF9CC2F5);
  static const brandBlueDark = Color(0xFF163A69);
  static const brandNavy = Color(0xFF0D2444);
  static const brandGold = Color(0xFFDAB579);

  // Themes

  static final ThemeData light = _baseTheme(_lightColors);
  static final ThemeData dark = _baseTheme(_darkColors);

  // Light color scheme

  static const _lightColors = ColorScheme.light(
    primary: brandBlue,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD6E4F8),
    onPrimaryContainer: Color(0xFF0D2444),

    secondary: Color(0xFF8C6828),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF8EACF),
    onSecondaryContainer: Color(0xFF4D3710),

    tertiary: Color(0xFF4A6382),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFDCE6F3),
    onTertiaryContainer: Color(0xFF1C3350),

    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),

    surface: Colors.white,
    onSurface: Color(0xFF16202E),
    onSurfaceVariant: Color(0xFF506074),

    outline: Color(0xFF718096),
    outlineVariant: Color(0xFFD0DAE6),

    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: brandBlue,

    inverseSurface: Color(0xFF263344),
    onInverseSurface: Color(0xFFEFF4FA),
    inversePrimary: brandBlueLight,

    surfaceContainerLowest: Color(0xFFF4F7FB),
    surfaceContainerLow: Color(0xFFEFF3F8),
    surfaceContainer: Color(0xFFE8EEF5),
    surfaceContainerHigh: Color(0xFFE1E8F1),
    surfaceContainerHighest: Color(0xFFD8E1EC),
  );

  // Dark color scheme

  static const _darkColors = ColorScheme.dark(
    primary: brandBlueLight,
    onPrimary: Color(0xFF0D2444),
    primaryContainer: Color(0xFF1B3F70),
    onPrimaryContainer: Color(0xFFD6E4F8),

    secondary: brandGold,
    onSecondary: Color(0xFF3D290B),
    secondaryContainer: Color(0xFF503B1C),
    onSecondaryContainer: Color(0xFFF8EACF),

    tertiary: Color(0xFFA9BFDC),
    onTertiary: Color(0xFF1A3150),
    tertiaryContainer: Color(0xFF2B4466),
    onTertiaryContainer: Color(0xFFD6E3F4),

    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),

    surface: Color(0xFF111A27),
    onSurface: Color(0xFFE4ECF6),
    onSurfaceVariant: Color(0xFFB4C2D4),

    outline: Color(0xFF8394A9),
    outlineVariant: Color(0xFF2E3E54),

    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: brandBlueLight,

    inverseSurface: Color(0xFFE4ECF6),
    onInverseSurface: Color(0xFF263344),
    inversePrimary: brandBlueDark,

    surfaceContainerLowest: Color(0xFF0A1019),
    surfaceContainerLow: Color(0xFF0E1622),
    surfaceContainer: Color(0xFF16212F),
    surfaceContainerHigh: Color(0xFF1E2B3C),
    surfaceContainerHighest: Color(0xFF283749),
  );

  // Shared base theme

  static ThemeData _baseTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;

    final scaffoldBackground = scheme.surfaceContainerLowest;
    final cardColor = scheme.surface;

    final interactiveColor = isDark
        ? scheme.primary
        : brandBlueDark;

    final actionBackground = interactiveColor;

    final actionForeground = isDark
        ? scheme.onPrimary
        : Colors.white;

    const actionRadius = BorderRadius.all(
      Radius.circular(14),
    );

    const actionShape = RoundedRectangleBorder(
      borderRadius: actionRadius,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );

    final inputRadius = BorderRadius.circular(14);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      primaryColor: scheme.primary,
      scaffoldBackgroundColor: scaffoldBackground,
      cardColor: cardColor,
      dividerColor: scheme.outlineVariant,
      fontFamily: 'Cairo',
      splashFactory: InkSparkle.splashFactory,

      // App bar

      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(
          color: scheme.onSurface,
        ),
      ),

      // Cards

      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.08),
        shape: shape,
      ),

      // Dialogs

      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: shape,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          color: scheme.onSurfaceVariant,
        ),
      ),

      // Bottom sheets

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
      ),

      // Navigation bar

      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,

        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) {
            final selected = states.contains(
              WidgetState.selected,
            );

            return TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: selected
                  ? FontWeight.w800
                  : FontWeight.w600,
              color: selected
                  ? interactiveColor
                  : scheme.onSurfaceVariant,
            );
          },
        ),

        iconTheme: WidgetStateProperty.resolveWith(
          (states) {
            final selected = states.contains(
              WidgetState.selected,
            );

            return IconThemeData(
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
              size: 23,
            );
          },
        ),
      ),

      // Bottom navigation bar

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardColor,
        selectedItemColor: interactiveColor,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // Filled buttons

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: actionBackground,
          foregroundColor: actionForeground,
          minimumSize: const Size(48, 48),
          shape: actionShape,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Outlined buttons

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: interactiveColor,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: scheme.outline),
          shape: actionShape,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Elevated buttons

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          elevation: 0,
          shape: actionShape,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Text buttons

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: interactiveColor,
          minimumSize: const Size(44, 44),
          shape: actionShape,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Icon buttons

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          highlightColor: interactiveColor.withValues(
            alpha: 0.10,
          ),
        ),
      ),

      // Floating action button

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: actionBackground,
        foregroundColor: actionForeground,
        elevation: 2,
        shape: shape,
      ),

      // Tab bar

      tabBarTheme: TabBarThemeData(
        dividerColor: scheme.outlineVariant,
        labelColor: interactiveColor,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: interactiveColor,
        labelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w600,
        ),
      ),

      // Input fields

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
        ),

        floatingLabelStyle: TextStyle(
          color: interactiveColor,
          fontWeight: FontWeight.w600,
        ),

        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
        ),

        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,

        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: scheme.outlineVariant,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: scheme.outline,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: interactiveColor,
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: scheme.error,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: scheme.error,
            width: 1.5,
          ),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(
              alpha: 0.50,
            ),
          ),
        ),
      ),

      // Text selection

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: interactiveColor,
        selectionColor: scheme.primary.withValues(
          alpha: 0.25,
        ),
        selectionHandleColor: interactiveColor,
      ),

      // Switches

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurface.withValues(
                alpha: 0.38,
              );
            }

            return states.contains(WidgetState.selected)
                ? actionForeground
                : scheme.outline;
          },
        ),

        trackColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurface.withValues(
                alpha: 0.12,
              );
            }

            return states.contains(WidgetState.selected)
                ? actionBackground
                : scheme.surfaceContainerHighest;
          },
        ),

        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurface.withValues(
                alpha: 0.12,
              );
            }

            return states.contains(WidgetState.selected)
                ? Colors.transparent
                : scheme.outline;
          },
        ),
      ),

      // Checkboxes

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return null;
            }

            return states.contains(WidgetState.selected)
                ? actionBackground
                : null;
          },
        ),

        checkColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return null;
            }

            return actionForeground;
          },
        ),

        side: BorderSide(color: scheme.outline),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),

      // Radio buttons

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurface.withValues(
                alpha: 0.38,
              );
            }

            return states.contains(WidgetState.selected)
                ? interactiveColor
                : scheme.outline;
          },
        ),
      ),

      // Sliders

      sliderTheme: SliderThemeData(
        activeTrackColor: interactiveColor,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: interactiveColor,
        overlayColor: interactiveColor.withValues(
          alpha: 0.12,
        ),
        valueIndicatorColor: actionBackground,
        valueIndicatorTextStyle: TextStyle(
          fontFamily: 'Cairo',
          color: actionForeground,
        ),
      ),

      // Progress indicators

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: interactiveColor,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),

      // Chips

      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerLow,

        labelStyle: TextStyle(
          fontFamily: 'Cairo',
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),

        secondaryLabelStyle: TextStyle(
          fontFamily: 'Cairo',
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),

        checkmarkColor: scheme.onPrimaryContainer,
        deleteIconColor: scheme.onSurfaceVariant,

        side: BorderSide(color: scheme.outlineVariant),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // List tiles

      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.onPrimaryContainer,
        selectedTileColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Snack bars

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        actionTextColor: scheme.inversePrimary,

        contentTextStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontFamily: 'Cairo',
        ),

        shape: actionShape,
      ),

      // Popup menus

      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: shape,

        textStyle: TextStyle(
          fontFamily: 'Cairo',
          color: scheme.onSurface,
        ),
      ),

      // Tooltips

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),

        textStyle: TextStyle(
          fontFamily: 'Cairo',
          color: scheme.onInverseSurface,
          fontSize: 12,
        ),
      ),

      // Dividers

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // Islamic decorative patterns

  static Color ornamentColor(Brightness brightness) {
    return brandGold.withValues(
      alpha: brightness == Brightness.dark ? 0.15 : 0.22,
    );
  }
}
