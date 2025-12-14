import 'package:flutter/material.dart';

class AppTheme {
  static const _green = Color(0xFF10B981);
  static const _blue = Color(0xFF2563EB);
  static const _brown = Color(0xFF8B5E3C);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(seedColor: _green);
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
    );

    return base.copyWith(
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      dividerTheme: const DividerThemeData(space: 1, thickness: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: colorScheme.outlineVariant),
        selectedColor: colorScheme.secondaryContainer,
        checkmarkColor: colorScheme.onSecondaryContainer,
        labelStyle: TextStyle(color: colorScheme.onSurface),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: colorScheme.surfaceVariant.withOpacity(0.45),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        indicatorColor: colorScheme.secondaryContainer,
        labelTextStyle: MaterialStateProperty.all(
          base.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
      extensions: const <ThemeExtension<dynamic>>[
        AppPalette(green: _green, blue: _blue, brown: _brown),
      ],
    );
  }
}

class AppPalette extends ThemeExtension<AppPalette> {
  final Color green;
  final Color blue;
  final Color brown;

  const AppPalette({required this.green, required this.blue, required this.brown});

  @override
  AppPalette copyWith({Color? green, Color? blue, Color? brown}) {
    return AppPalette(
      green: green ?? this.green,
      blue: blue ?? this.blue,
      brown: brown ?? this.brown,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      green: Color.lerp(green, other.green, t) ?? green,
      blue: Color.lerp(blue, other.blue, t) ?? blue,
      brown: Color.lerp(brown, other.brown, t) ?? brown,
    );
  }
}
