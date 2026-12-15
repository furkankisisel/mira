import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../tokens/typography.dart';
import '../tokens/radii.dart';
import 'theme_tint.dart';
import 'package:mira/l10n/app_localizations.dart';

/// Theme variations based on different accent colors from our design system
class ThemeVariations {
  ThemeVariations._();

  /// Available theme variants
  /// Available theme variants
  static const List<ThemeVariant> variants = [
    ThemeVariant.cotton,
    ThemeVariant.terracotta,
    ThemeVariant.fjord,
    ThemeVariant.sandstone,
    ThemeVariant.moss,
    ThemeVariant.heather,
    ThemeVariant.amber,
    ThemeVariant.basalt,
  ];

  /// Generate light theme for a specific variant
  static ThemeData light(ThemeVariant variant) {
    final base = ThemeData.light(useMaterial3: true);
    final config = variant.config;

    final scheme = _withThemeSurfaces(
      ColorScheme.fromSeed(
        seedColor: config.primary,
        surface: config.lightSurface,
        surfaceContainerHighest: config.lightBackground,
      ),
      config,
      isDark: false,
    );

    return base.copyWith(
      colorScheme: scheme,
      extensions: [ThemeTint(config.primary)],
      scaffoldBackgroundColor: config.lightBackground,
      textTheme: AppTypography.build(base.textTheme),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      // Make popups/sheets match page background
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: config.lightBackground,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: config.lightBackground,
      ),
      dialogTheme: DialogThemeData(backgroundColor: config.lightBackground),
      popupMenuTheme: PopupMenuThemeData(color: config.lightBackground),
      cardTheme: CardThemeData(
        color: config.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: config.lightSurface,
        selectedColor: config.primary.withValues(alpha: 0.14),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: IconThemeData(color: config.primary),
      // The bar is part of the page, not a band on top of it.
      appBarTheme: AppBarTheme(
        backgroundColor: config.lightBackground,
        foregroundColor: scheme.onSurface,
        // Otherwise a transparent app bar counts as black and gets white icons.
        systemOverlayStyle: SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -.5,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: config.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: config.primary.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: config.primary);
          }
          return IconThemeData(color: scheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(color: config.primary, fontSize: 12);
          }
          return TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
        }),
      ),
      // --- BUTTON THEMES (Cotton Style) ---
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 2, // Soft lift
          shadowColor: config.primary.withValues(alpha: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          side: BorderSide(color: config.primary.withValues(alpha: 0.5)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Generate dark theme for a specific variant
  static ThemeData dark(ThemeVariant variant) {
    final base = ThemeData.dark(useMaterial3: true);
    final config = variant.config;

    final scheme = _withThemeSurfaces(
      ColorScheme.fromSeed(
        seedColor: config.primary,
        brightness: Brightness.dark,
        surface: config.darkSurface,
        surfaceContainerHighest: config.darkBackground,
      ),
      config,
      isDark: true,
    );

    return base.copyWith(
      colorScheme: scheme,
      extensions: [ThemeTint(config.primary)],
      scaffoldBackgroundColor: config.darkBackground,
      textTheme: AppTypography.build(
        base.textTheme.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      // Make popups/sheets match page background
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: config.darkBackground,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: config.darkBackground,
      ),
      dialogTheme: DialogThemeData(backgroundColor: config.darkBackground),
      popupMenuTheme: PopupMenuThemeData(color: config.darkBackground),
      cardTheme: CardThemeData(
        color: config.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: config.dark(.17),
        selectedColor: config.primary.withValues(alpha: 0.22),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: IconThemeData(color: config.primary),
      // The bar is part of the page, not a band on top of it.
      appBarTheme: AppBarTheme(
        backgroundColor: config.darkBackground,
        foregroundColor: scheme.onSurface,
        // Otherwise a transparent app bar counts as black and gets white icons.
        systemOverlayStyle: SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -.5,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: config.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: config.primary.withValues(alpha: 0.24),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: config.primary);
          }
          return IconThemeData(color: scheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(color: config.primary, fontSize: 12);
          }
          return TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
        }),
      ),
      // --- BUTTON THEMES (Cotton Style) ---
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          side: BorderSide(color: config.primary.withValues(alpha: 0.5)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Pages and cards carry a breath of the theme's colour, so that a theme is
  /// seen everywhere and not only on a button.
  static ColorScheme _withThemeSurfaces(
    ColorScheme scheme,
    ThemeConfig config, {
    required bool isDark,
  }) {
    if (isDark) {
      return scheme.copyWith(
        surface: config.darkSurface,
        surfaceContainerLowest: config.dark(.04),
        surfaceContainerLow: config.dark(.09),
        surfaceContainer: config.dark(.12),
        surfaceContainerHigh: config.dark(.16),
        surfaceContainerHighest: config.dark(.21),
        secondaryContainer: config.dark(.24),
      );
    }

    return scheme.copyWith(
      surface: config.lightSurface,
      surfaceContainerLowest: config.lightSurface,
      surfaceContainerLow: config.light(.04),
      surfaceContainer: config.light(.09),
      surfaceContainerHigh: config.light(.12),
      surfaceContainerHighest: config.light(.16),
      secondaryContainer: config.light(.14),
    );
  }
}

/// Available theme variants
enum ThemeVariant {
  cotton,
  terracotta,
  fjord,
  sandstone,
  moss,
  heather,
  amber,
  basalt;

  String getDisplayName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    return switch (this) {
      ThemeVariant.cotton => l10n.themeCotton,
      ThemeVariant.terracotta => 'Terracotta',
      ThemeVariant.fjord => isTr ? 'Kuzey Fiyordu' : 'Nordic Fjord',
      ThemeVariant.sandstone => isTr ? 'Kumlu Taş' : 'Sandstone',
      ThemeVariant.moss => isTr ? 'Orman Yosunu' : 'Forest Moss',
      ThemeVariant.heather => isTr ? 'Funda Sisi' : 'Heather Mist',
      ThemeVariant.amber => isTr ? 'Sıcak Kehribar' : 'Warm Amber',
      ThemeVariant.basalt => isTr ? 'Volkanik Bazalt' : 'Basalt Stone',
    };
  }

  String getDescription(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    return switch (this) {
      ThemeVariant.cotton =>
        isTr ? 'Nötr, huzurlu adaçayı ve doğal keten' : l10n.themeCottonDesc,
      ThemeVariant.terracotta => isTr
          ? 'Sıcak pişmiş kil ve doğal seramik dokusu'
          : 'Warm baked clay and earthy ceramic warmth',
      ThemeVariant.fjord => isTr
          ? 'İskandinav denizleri ve sakin sis mavisi'
          : 'Serene Scandinavian sea and mist blue',
      ThemeVariant.sandstone => isTr
          ? 'Sakin kumullar, yulaf ve ham ahşap tonları'
          : 'Calm coastal dunes, oat, and raw wood',
      ThemeVariant.moss => isTr
          ? 'Kuzey çam ormanları ve kadifemsi yosun'
          : 'Nordic pine woods and velvety mountain moss',
      ThemeVariant.heather => isTr
          ? 'Bozkır fundalıkları ve dingin alacakaranlık'
          : 'Moorland heather and tranquil twilight dusk',
      ThemeVariant.amber => isTr
          ? 'Hygge mum ışığı ve bal kehribarı parıltısı'
          : 'Hygge candlelight and golden honey glow',
      ThemeVariant.basalt => isTr
          ? 'Yalın mineral grisi, minimalist granit ve taş dokusu'
          : 'Pure mineral grey, minimalist granite and stone texture',
    };
  }

  bool get isPremium {
    return switch (this) {
      ThemeVariant.cotton => false,
      ThemeVariant.terracotta => false,
      ThemeVariant.fjord => false,
      ThemeVariant.sandstone => false,
      ThemeVariant.moss => true,
      ThemeVariant.heather => true,
      ThemeVariant.amber => true,
      ThemeVariant.basalt => true,
    };
  }
}

/// Extension to get theme configuration for each variant
extension ThemeVariantConfig on ThemeVariant {
  ThemeConfig get config => switch (this) {
        ThemeVariant.cotton => const ThemeConfig(primary: Color(0xFF5B6B4F)),
        ThemeVariant.terracotta =>
          const ThemeConfig(primary: Color(0xFFC07355)),
        ThemeVariant.fjord => const ThemeConfig(primary: Color(0xFF4A6E82)),
        ThemeVariant.sandstone => const ThemeConfig(primary: Color(0xFF9E846A)),
        ThemeVariant.moss => const ThemeConfig(primary: Color(0xFF3F6D55)),
        ThemeVariant.heather => const ThemeConfig(primary: Color(0xFF7A688A)),
        ThemeVariant.amber => const ThemeConfig(primary: Color(0xFFC28135)),
        ThemeVariant.basalt => const ThemeConfig(primary: Color(0xFF525252)),
      };
}

/// Theme configuration class. Everything else follows from [primary]: paper
/// with a breath of the colour by day, charcoal with a glow of it at night.
class ThemeConfig {
  const ThemeConfig({required this.primary});

  final Color primary;

  /// [amount] of the theme's colour in the colour of a page.
  Color light(double amount) =>
      Color.lerp(const Color(0xFFFCFBF9), primary, amount)!;
  Color dark(double amount) =>
      Color.lerp(const Color(0xFF0E0F0E), primary, amount)!;

  Color get lightBackground => light(.07);
  Color get lightSurface => Color.lerp(Colors.white, primary, .015)!;
  Color get darkBackground => dark(.07);
  Color get darkSurface => dark(.13);
}
