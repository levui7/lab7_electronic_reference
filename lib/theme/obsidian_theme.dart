import 'package:material_ui/material_ui.dart';

class ObsidianPalette {
  const ObsidianPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceHover,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
  });

  static const ObsidianPalette dark = ObsidianPalette(
    brightness: Brightness.dark,
    background: Color(0xFF1E1E1E),
    surface: Color(0xFF252525),
    surfaceHover: Color(0xFF2C2C2C),
    border: Color(0xFF3A3A3A),
    text: Color(0xFFDCDEDE),
    muted: Color(0xFF9A9A9A),
    accent: Color(0xFF7F6DF2),
    accentText: Color(0xFFB9A6FF),
    accentSoft: Color(0x2B7F6DF2),
  );

  static const ObsidianPalette light = ObsidianPalette(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F6F6),
    surfaceHover: Color(0xFFEBEBEB),
    border: Color(0xFFDDDDDD),
    text: Color(0xFF2E2E2E),
    muted: Color(0xFF7A7A7A),
    accent: Color(0xFF6C59E0),
    accentText: Color(0xFF4F3FB0),
    accentSoft: Color(0x1A6C59E0),
  );

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceHover;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentText;
  final Color accentSoft;

  static ObsidianPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class ObsidianTheme {
  const ObsidianTheme._();

  static ThemeData data(ObsidianPalette palette) {
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(color: palette.border),
    );

    final ColorScheme scheme = palette.brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: palette.accent,
            onPrimary: Colors.white,
            secondary: palette.surface,
            onSecondary: palette.text,
            surface: palette.background,
            onSurface: palette.text,
            outline: palette.border,
            error: const Color(0xFFE06C75),
            onError: const Color(0xFF1E1E1E),
          )
        : ColorScheme.light(
            primary: palette.accent,
            onPrimary: Colors.white,
            secondary: palette.surface,
            onSecondary: palette.text,
            surface: palette.background,
            onSurface: palette.text,
            outline: palette.border,
            error: const Color(0xFFC0392B),
            onError: Colors.white,
          );

    return ThemeData(
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      cardColor: palette.surface,
      dividerColor: palette.border,
      primaryColor: palette.accent,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: TextStyle(
          color: palette.text,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: palette.muted, size: 20),
      ),
      iconTheme: IconThemeData(color: palette.muted, size: 20),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: palette.text, fontSize: 16, height: 1.6),
        bodyMedium: TextStyle(color: palette.text, fontSize: 14, height: 1.5),
        bodySmall: TextStyle(color: palette.muted, fontSize: 12, height: 1.4),
        titleMedium: TextStyle(
          color: palette.text,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        isDense: true,
        hintStyle: TextStyle(color: palette.muted, fontSize: 13),
        prefixIconColor: palette.muted,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: palette.accent),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      listTileTheme: ListTileThemeData(
        dense: true,
        textColor: palette.text,
        iconColor: palette.muted,
        selectedColor: palette.accentText,
        selectedTileColor: palette.accentSoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.accentSoft,
        selectedColor: palette.accentSoft,
        side: BorderSide(color: palette.border),
        labelStyle: TextStyle(color: palette.accentText, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: palette.surface),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.surfaceHover,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        textStyle: TextStyle(color: palette.text, fontSize: 12),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.accentSoft,
        selectionHandleColor: palette.accent,
      ),
    );
  }
}
