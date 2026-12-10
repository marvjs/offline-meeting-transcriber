import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// {@template app_theme}
/// Generates the light and dark themes used by the application.
///
/// Most applications only need to provide a ///
/// ```dart
/// const appTheme = AppTheme(
///   seedColor: Color(0xFF123A63),
/// );
/// ```
///
/// The seed color generates coordinated primary, container, surface, outline,
/// navigation, input, button, and component colors for light and dark modes.
///
/// Optional secondary and tertiary seeds can be provided when the application's
/// visual identity requires more than one brand color.
/// {@endtemplate}
class AppTheme {
  /// {@macro app_theme}
  const AppTheme({
    this.seedColor = AppColors.defaultSeed,
    this.secondarySeedColor,
    this.tertiarySeedColor,
  });

  /// The main brand color from which the primary palette is generated.
  final Color seedColor;

  /// An optional seed used to generate the secondary palette.
  ///
  /// When omitted, Flutter derives the secondary palette from [seedColor].
  final Color? secondarySeedColor;

  /// An optional seed used to generate the tertiary palette.
  ///
  /// When omitted, Flutter derives the tertiary palette from [seedColor].
  final Color? tertiarySeedColor;

  /// The application's light [ThemeData].
  ThemeData get lightTheme {
    return _buildTheme(Brightness.light);
  }

  /// The application's dark [ThemeData].
  ThemeData get darkTheme {
    return _buildTheme(Brightness.dark);
  }

  /// Alias for [lightTheme].
  ///
  /// This can be retained temporarily if existing applications currently use:
  ///
  /// ```dart
  /// const AppTheme().themeData
  /// ```
  ThemeData get themeData => lightTheme;

  /// Creates the color scheme for the given [brightness].
  ColorScheme colorScheme(Brightness brightness) {
    final primaryScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    final secondaryScheme = secondarySeedColor == null
        ? null
        : ColorScheme.fromSeed(
            seedColor: secondarySeedColor!,
            brightness: brightness,
          );

    final tertiaryScheme = tertiarySeedColor == null
        ? null
        : ColorScheme.fromSeed(
            seedColor: tertiarySeedColor!,
            brightness: brightness,
          );

    return primaryScheme.copyWith(
      secondary: secondaryScheme?.primary,
      onSecondary: secondaryScheme?.onPrimary,
      secondaryContainer: secondaryScheme?.primaryContainer,
      onSecondaryContainer: secondaryScheme?.onPrimaryContainer,
      secondaryFixed: secondaryScheme?.primaryFixed,
      secondaryFixedDim: secondaryScheme?.primaryFixedDim,
      onSecondaryFixed: secondaryScheme?.onPrimaryFixed,
      onSecondaryFixedVariant: secondaryScheme?.onPrimaryFixedVariant,
      tertiary: tertiaryScheme?.primary,
      onTertiary: tertiaryScheme?.onPrimary,
      tertiaryContainer: tertiaryScheme?.primaryContainer,
      onTertiaryContainer: tertiaryScheme?.onPrimaryContainer,
      tertiaryFixed: tertiaryScheme?.primaryFixed,
      tertiaryFixedDim: tertiaryScheme?.primaryFixedDim,
      onTertiaryFixed: tertiaryScheme?.onPrimaryFixed,
      onTertiaryFixedVariant: tertiaryScheme?.onPrimaryFixedVariant,
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = this.colorScheme(brightness);
    final textTheme = _buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,

      // -----------------------------------------------------------------------
      // General
      // -----------------------------------------------------------------------

      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: textTheme,
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
      ),
      primaryIconTheme: IconThemeData(
        color: colorScheme.onPrimary,
      ),
      disabledColor: colorScheme.onSurface.withValues(alpha: 0.38),

      // -----------------------------------------------------------------------
      // Bars and navigation
      // -----------------------------------------------------------------------

      appBarTheme: _appBarTheme(
        colorScheme: colorScheme,
        textTheme: textTheme,
        brightness: brightness,
      ),
      bottomAppBarTheme: _bottomAppBarTheme(colorScheme),
      bottomNavigationBarTheme: _bottomNavigationBarTheme(colorScheme),
      navigationBarTheme: _navigationBarTheme(
        colorScheme,
        textTheme,
      ),
      navigationRailTheme: _navigationRailTheme(
        colorScheme,
        textTheme,
      ),
      navigationDrawerTheme: _navigationDrawerTheme(colorScheme),
      drawerTheme: _drawerTheme(colorScheme),
      tabBarTheme: _tabBarTheme(
        colorScheme,
        textTheme,
      ),

      // -----------------------------------------------------------------------
      // Buttons
      // -----------------------------------------------------------------------

      elevatedButtonTheme: _elevatedButtonTheme(
        colorScheme,
        textTheme,
      ),
      filledButtonTheme: _filledButtonTheme(
        colorScheme,
        textTheme,
      ),
      outlinedButtonTheme: _outlinedButtonTheme(
        colorScheme,
        textTheme,
      ),
      textButtonTheme: _textButtonTheme(
        colorScheme,
        textTheme,
      ),
      iconButtonTheme: _iconButtonTheme(colorScheme),

      // -----------------------------------------------------------------------
      // Forms and selections
      // -----------------------------------------------------------------------

      inputDecorationTheme: _inputDecorationTheme(
        colorScheme,
        textTheme,
      ),
      textSelectionTheme: _textSelectionTheme(colorScheme),
      checkboxTheme: _checkboxTheme(colorScheme),
      radioTheme: _radioTheme(colorScheme),
      switchTheme: _switchTheme(colorScheme),
      sliderTheme: _sliderTheme(colorScheme),

      // -----------------------------------------------------------------------
      // Surfaces
      // -----------------------------------------------------------------------

      cardTheme: _cardTheme(colorScheme),
      dialogTheme: _dialogTheme(
        colorScheme,
        textTheme,
      ),
      bottomSheetTheme: _bottomSheetTheme(colorScheme),
      dividerTheme: _dividerTheme(colorScheme),
      listTileTheme: _listTileTheme(
        colorScheme,
        textTheme,
      ),
      expansionTileTheme: _expansionTileTheme(colorScheme),
      menuTheme: _menuTheme(colorScheme),
      popupMenuTheme: _popupMenuTheme(colorScheme),
      tooltipTheme: _tooltipTheme(
        colorScheme,
        textTheme,
      ),

      // -----------------------------------------------------------------------
      // Feedback and indicators
      // -----------------------------------------------------------------------

      snackBarTheme: _snackBarTheme(
        colorScheme,
        textTheme,
      ),
      progressIndicatorTheme: _progressIndicatorTheme(colorScheme),
      chipTheme: _chipTheme(
        colorScheme,
        textTheme,
      ),
      badgeTheme: _badgeTheme(
        colorScheme,
        textTheme,
      ),
      bannerTheme: _bannerTheme(
        colorScheme,
        textTheme,
      ),
    );
  }

  // ===========================================================================
  // Typography
  // ===========================================================================

  TextTheme _buildTextTheme(ColorScheme colorScheme) {
    return uiTextTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
      decorationColor: colorScheme.onSurface,
    );
  }

  /// The content text theme based on [ContentTextStyle].
  ///
  /// This remains available for content-heavy experiences that use a different
  /// typeface or typography system from the main application UI.
  static final TextTheme contentTextTheme = TextTheme(
    displayLarge: ContentTextStyle.headline1,
    displayMedium: ContentTextStyle.headline2,
    displaySmall: ContentTextStyle.headline3,
    headlineMedium: ContentTextStyle.headline4,
    headlineSmall: ContentTextStyle.headline5,
    titleLarge: ContentTextStyle.headline6,
    titleMedium: ContentTextStyle.subtitle1,
    titleSmall: ContentTextStyle.subtitle2,
    bodyLarge: ContentTextStyle.bodyText1,
    bodyMedium: ContentTextStyle.bodyText2,
    labelLarge: ContentTextStyle.button,
    bodySmall: ContentTextStyle.caption,
    labelSmall: ContentTextStyle.overline,
  );

  /// The main UI text theme based on [UITextStyle].
  static final TextTheme uiTextTheme = TextTheme(
    displayLarge: UITextStyle.headline1,
    displayMedium: UITextStyle.headline2,
    displaySmall: UITextStyle.headline3,
    headlineMedium: UITextStyle.headline4,
    headlineSmall: UITextStyle.headline5,
    titleLarge: UITextStyle.headline6,
    titleMedium: UITextStyle.subtitle1,
    titleSmall: UITextStyle.subtitle2,
    bodyLarge: UITextStyle.bodyText1,
    bodyMedium: UITextStyle.bodyText2,
    labelLarge: UITextStyle.button,
    bodySmall: UITextStyle.caption,
    labelSmall: UITextStyle.overline,
  );

  // ===========================================================================
  // App bar
  // ===========================================================================

  AppBarTheme _appBarTheme({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required Brightness brightness,
  }) {
    return AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
      ),
      actionsIconTheme: IconThemeData(
        color: colorScheme.onSurface,
      ),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      systemOverlayStyle: brightness == Brightness.light
          ? SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colorScheme.surface,
            )
          : SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colorScheme.surface,
            ),
    );
  }

  // ===========================================================================
  // Navigation
  // ===========================================================================

  BottomAppBarThemeData _bottomAppBarTheme(ColorScheme colorScheme) {
    return BottomAppBarThemeData(
      elevation: 0,
      color: colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
      ),
    );
  }

  BottomNavigationBarThemeData _bottomNavigationBarTheme(
    ColorScheme colorScheme,
  ) {
    return BottomNavigationBarThemeData(
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      backgroundColor: colorScheme.surfaceContainer,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      selectedIconTheme: IconThemeData(
        color: colorScheme.primary,
      ),
      unselectedIconTheme: IconThemeData(
        color: colorScheme.onSurfaceVariant,
      ),
      selectedLabelStyle: UITextStyle.caption.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: UITextStyle.caption.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  NavigationBarThemeData _navigationBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return NavigationBarThemeData(
      elevation: 0,
      height: 72,
      backgroundColor: colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colorScheme.secondaryContainer,
      indicatorShape: const StadiumBorder(),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return IconThemeData(
              color: colorScheme.onSurface.withValues(alpha: 0.38),
            );
          }

          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: colorScheme.onSecondaryContainer,
            );
          }

          return IconThemeData(
            color: colorScheme.onSurfaceVariant,
          );
        },
      ),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return (textTheme.labelMedium ?? UITextStyle.caption).copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.38),
            );
          }

          if (states.contains(WidgetState.selected)) {
            return (textTheme.labelMedium ?? UITextStyle.caption).copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            );
          }

          return (textTheme.labelMedium ?? UITextStyle.caption).copyWith(
            color: colorScheme.onSurfaceVariant,
          );
        },
      ),
    );
  }

  NavigationRailThemeData _navigationRailTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return NavigationRailThemeData(
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainer,
      indicatorColor: colorScheme.secondaryContainer,
      indicatorShape: const StadiumBorder(),
      selectedIconTheme: IconThemeData(
        color: colorScheme.onSecondaryContainer,
      ),
      unselectedIconTheme: IconThemeData(
        color: colorScheme.onSurfaceVariant,
      ),
      selectedLabelTextStyle:
          (textTheme.labelMedium ?? UITextStyle.bodyText2).copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle:
          (textTheme.labelMedium ?? UITextStyle.bodyText2).copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  NavigationDrawerThemeData _navigationDrawerTheme(
    ColorScheme colorScheme,
  ) {
    return NavigationDrawerThemeData(
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colorScheme.secondaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: colorScheme.onSecondaryContainer,
            );
          }

          return IconThemeData(
            color: colorScheme.onSurfaceVariant,
          );
        },
      ),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return UITextStyle.bodyText2.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            );
          }

          return UITextStyle.bodyText2.copyWith(
            color: colorScheme.onSurfaceVariant,
          );
        },
      ),
    );
  }

  DrawerThemeData _drawerTheme(ColorScheme colorScheme) {
    return DrawerThemeData(
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      endShape: const RoundedRectangleBorder(),
    );
  }

  TabBarThemeData _tabBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final labelStyle = textTheme.labelLarge ?? UITextStyle.button;

    return TabBarThemeData(
      dividerColor: colorScheme.outlineVariant,
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      labelStyle: labelStyle.copyWith(
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: labelStyle,
      labelPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md + AppSpacing.xxs,
      ),
      indicatorColor: colorScheme.primary,
      indicatorSize: TabBarIndicatorSize.label,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          width: 3,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  // ===========================================================================
  // Buttons
  // ===========================================================================

  FilledButtonThemeData _filledButtonTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, 56),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.xlg,
            vertical: AppSpacing.lg,
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: const WidgetStatePropertyAll(
          StadiumBorder(),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.12);
            }

            return colorScheme.primary;
          },
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }

            return colorScheme.onPrimary;
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return colorScheme.onPrimary.withValues(alpha: 0.12);
            }

            if (states.contains(WidgetState.hovered)) {
              return colorScheme.onPrimary.withValues(alpha: 0.08);
            }

            if (states.contains(WidgetState.focused)) {
              return colorScheme.onPrimary.withValues(alpha: 0.10);
            }

            return null;
          },
        ),
      ),
    );
  }

  ElevatedButtonThemeData _elevatedButtonTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: WidgetStateProperty.resolveWith<double>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return 0;
            }

            if (states.contains(WidgetState.pressed)) {
              return 1;
            }

            return 2;
          },
        ),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, 56),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.xlg,
            vertical: AppSpacing.lg,
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: const WidgetStatePropertyAll(
          StadiumBorder(),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.12);
            }

            return colorScheme.primary;
          },
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }

            return colorScheme.onPrimary;
          },
        ),
        surfaceTintColor: const WidgetStatePropertyAll(
          Colors.transparent,
        ),
      ),
    );
  }

  OutlinedButtonThemeData _outlinedButtonTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return OutlinedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, 56),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.xlg,
            vertical: AppSpacing.lg,
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: const WidgetStatePropertyAll(
          StadiumBorder(),
        ),
        backgroundColor: const WidgetStatePropertyAll(
          Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }

            return colorScheme.primary;
          },
        ),
        side: WidgetStateProperty.resolveWith<BorderSide>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
              );
            }

            return BorderSide(
              color: colorScheme.outline,
            );
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return colorScheme.primary.withValues(alpha: 0.12);
            }

            if (states.contains(WidgetState.hovered)) {
              return colorScheme.primary.withValues(alpha: 0.08);
            }

            if (states.contains(WidgetState.focused)) {
              return colorScheme.primary.withValues(alpha: 0.10);
            }

            return null;
          },
        ),
      ),
    );
  }

  TextButtonThemeData _textButtonTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return TextButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, 48),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: const WidgetStatePropertyAll(
          StadiumBorder(),
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }

            return colorScheme.primary;
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return colorScheme.primary.withValues(alpha: 0.12);
            }

            if (states.contains(WidgetState.hovered)) {
              return colorScheme.primary.withValues(alpha: 0.08);
            }

            if (states.contains(WidgetState.focused)) {
              return colorScheme.primary.withValues(alpha: 0.10);
            }

            return null;
          },
        ),
      ),
    );
  }

  IconButtonThemeData _iconButtonTheme(ColorScheme colorScheme) {
    return IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }

            if (states.contains(WidgetState.selected)) {
              return colorScheme.onSecondaryContainer;
            }

            return colorScheme.onSurfaceVariant;
          },
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.secondaryContainer;
            }

            return null;
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // Inputs
  // ===========================================================================

  InputDecorationTheme _inputDecorationTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final enabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      borderSide: BorderSide(
        color: colorScheme.outline,
      ),
    );

    final disabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      borderSide: BorderSide(
        color: colorScheme.onSurface.withValues(alpha: 0.12),
      ),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      borderSide: BorderSide(
        width: 2,
        color: colorScheme.primary,
      ),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      borderSide: BorderSide(
        color: colorScheme.error,
      ),
    );

    final focusedErrorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      borderSide: BorderSide(
        width: 2,
        color: colorScheme.error,
      ),
    );

    return InputDecorationTheme(
      filled: true,
      isDense: true,
      fillColor: colorScheme.surfaceContainerHighest,
      hoverColor: colorScheme.onSurface.withValues(alpha: 0.04),
      focusColor: colorScheme.primary.withValues(alpha: 0.08),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      border: enabledBorder,
      enabledBorder: enabledBorder,
      disabledBorder: disabledBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
      prefixIconColor: colorScheme.onSurfaceVariant,
      suffixIconColor: colorScheme.onSurfaceVariant,
      iconColor: colorScheme.onSurfaceVariant,
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      floatingLabelStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.primary,
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      helperStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      errorStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.error,
      ),
    );
  }

  TextSelectionThemeData _textSelectionTheme(
    ColorScheme colorScheme,
  ) {
    return TextSelectionThemeData(
      cursorColor: colorScheme.primary,
      selectionColor: colorScheme.primary.withValues(alpha: 0.30),
      selectionHandleColor: colorScheme.primary,
    );
  }

  // ===========================================================================
  // Selection controls
  // ===========================================================================

  CheckboxThemeData _checkboxTheme(ColorScheme colorScheme) {
    return CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.xxs),
      ),
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }

          return Colors.transparent;
        },
      ),
      checkColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }

          return null;
        },
      ),
      side: BorderSide(
        color: colorScheme.outline,
        width: 1.5,
      ),
    );
  }

  RadioThemeData _radioTheme(ColorScheme colorScheme) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }

          return colorScheme.onSurfaceVariant;
        },
      ),
    );
  }

  SwitchThemeData _switchTheme(ColorScheme colorScheme) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }

          return colorScheme.outline;
        },
      ),
      trackColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }

          return colorScheme.surfaceContainerHighest;
        },
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }

          return colorScheme.outline;
        },
      ),
    );
  }

  SliderThemeData _sliderTheme(ColorScheme colorScheme) {
    return SliderThemeData(
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: colorScheme.secondaryContainer,
      thumbColor: colorScheme.primary,
      overlayColor: colorScheme.primary.withValues(alpha: 0.12),
      valueIndicatorColor: colorScheme.inverseSurface,
      valueIndicatorTextStyle: TextStyle(
        color: colorScheme.onInverseSurface,
      ),
    );
  }

  // ===========================================================================
  // Surfaces
  // ===========================================================================

  CardThemeData _cardTheme(ColorScheme colorScheme) {
    return CardThemeData(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        side: BorderSide(
          color: colorScheme.outlineVariant,
        ),
      ),
    );
  }

  DialogThemeData _dialogTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return DialogThemeData(
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
    );
  }

  BottomSheetThemeData _bottomSheetTheme(
    ColorScheme colorScheme,
  ) {
    return BottomSheetThemeData(
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      backgroundColor: colorScheme.surfaceContainerLow,
      modalBackgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      dragHandleColor: colorScheme.onSurfaceVariant,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.lg),
          topRight: Radius.circular(AppSpacing.lg),
        ),
      ),
    );
  }

  DividerThemeData _dividerTheme(ColorScheme colorScheme) {
    return DividerThemeData(
      color: colorScheme.outlineVariant,
      space: AppSpacing.lg,
      thickness: AppSpacing.xxxs,
    );
  }

  ListTileThemeData _listTileTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return ListTileThemeData(
      iconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.onSurface,
      selectedColor: colorScheme.onSecondaryContainer,
      selectedTileColor: colorScheme.secondaryContainer,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      titleTextStyle: textTheme.bodyLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
    );
  }

  ExpansionTileThemeData _expansionTileTheme(
    ColorScheme colorScheme,
  ) {
    return ExpansionTileThemeData(
      iconColor: colorScheme.primary,
      collapsedIconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.onSurface,
      collapsedTextColor: colorScheme.onSurface,
      backgroundColor: colorScheme.surfaceContainerLow,
      collapsedBackgroundColor: Colors.transparent,
      tilePadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
      ),
      childrenPadding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: AppSpacing.lg,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
    );
  }

  MenuThemeData _menuTheme(ColorScheme colorScheme) {
    return MenuThemeData(
      style: MenuStyle(
        elevation: const WidgetStatePropertyAll(3),
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainer,
        ),
        surfaceTintColor: const WidgetStatePropertyAll(
          Colors.transparent,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
          ),
        ),
      ),
    );
  }

  PopupMenuThemeData _popupMenuTheme(ColorScheme colorScheme) {
    return PopupMenuThemeData(
      elevation: 3,
      color: colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      textStyle: UITextStyle.bodyText2.copyWith(
        color: colorScheme.onSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
    );
  }

  TooltipThemeData _tooltipTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      textStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onInverseSurface,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
    );
  }

  // ===========================================================================
  // Feedback
  // ===========================================================================

  SnackBarThemeData _snackBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return SnackBarThemeData(
      elevation: 4,
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.inverseSurface,
      actionTextColor: colorScheme.inversePrimary,
      disabledActionTextColor:
          colorScheme.onInverseSurface.withValues(alpha: 0.38),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onInverseSurface,
      ),
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
    );
  }

  ProgressIndicatorThemeData _progressIndicatorTheme(
    ColorScheme colorScheme,
  ) {
    return ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.secondaryContainer,
      circularTrackColor: colorScheme.secondaryContainer,
    );
  }

  ChipThemeData _chipTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return ChipThemeData(
      elevation: 0,
      pressElevation: 0,
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: colorScheme.secondaryContainer,
      disabledColor: colorScheme.onSurface.withValues(alpha: 0.12),
      checkmarkColor: colorScheme.onSecondaryContainer,
      deleteIconColor: colorScheme.onSurfaceVariant,
      side: BorderSide(
        color: colorScheme.outlineVariant,
      ),
      labelStyle: textTheme.labelLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        color: colorScheme.onSecondaryContainer,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      shape: const StadiumBorder(),
    );
  }

  BadgeThemeData _badgeTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return BadgeThemeData(
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      textStyle: textTheme.labelSmall?.copyWith(
        color: colorScheme.onError,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
      ),
    );
  }

  MaterialBannerThemeData _bannerTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return MaterialBannerThemeData(
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
    );
  }
}