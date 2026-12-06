import 'package:material_ui/material_ui.dart';

class LoomTheme {
  static const neon = Color(0xff9a5a43);
  static const electric = Color(0xffc98b69);

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: neon,
      brightness: brightness,
      primary: dark ? const Color(0xffe5b89e) : const Color(0xff593b31),
      secondary: dark ? const Color(0xffc98b69) : const Color(0xff9a5a43),
      surface: dark ? const Color(0xff191715) : const Color(0xfffffdfa),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: base,
      scaffoldBackgroundColor: dark
          ? const Color(0xff11100f)
          : const Color(0xfff7f4ef),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xff11100f)
            : const Color(0xfff7f4ef),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xff1b1917) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: dark ? const Color(0xff332e2a) : const Color(0xffece6df),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xff1b1917) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: dark ? const Color(0xff39332e) : const Color(0xffe8e1d9),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: base.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xff171513) : Colors.white,
        indicatorColor: base.primary.withValues(alpha: .14),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
