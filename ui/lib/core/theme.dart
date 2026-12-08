import 'package:material_ui/material_ui.dart';

abstract final class NeuralTheme {
  static const background = Color(0xff050b16);
  static const surface = Color(0xff0c1929);
  static const edge = Color(0xff20445b);
  static const cyan = Color(0xff77f5ef);
  static const muted = Color(0xffa0b8cf);
  static ThemeData build() => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: cyan, secondary: Color(0xff75aaff), surface: surface,
      onPrimary: background, onSurface: Color(0xffe7f4ff),
    ),
    scaffoldBackgroundColor: background,
    dividerColor: edge,
    cardTheme: const CardThemeData(color: surface, elevation: 0),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true, fillColor: surface,
      border: OutlineInputBorder(borderSide: BorderSide(color: edge)),
    ),
  );
}
