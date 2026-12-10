import 'package:material_ui/material_ui.dart';

/// Paleta neobrutalista con temática futbolera:
/// césped, tarjeta amarilla, tarjeta roja y tinta negra.
abstract final class NeoColors {
  static const ink = Color(0xFF111111);
  static const paper = Color(0xFFFFF4DE);
  static const white = Color(0xFFFFFFFF);
  static const pitch = Color(0xFF2FD67B); // césped
  static const pitchDark = Color(0xFF1B9E55);
  static const yellowCard = Color(0xFFFFD60A); // tarjeta amarilla
  static const redCard = Color(0xFFFF4F4F); // tarjeta roja
  static const sky = Color(0xFF5CC8FF);
  static const pink = Color(0xFFFF8BD1);
  static const orange = Color(0xFFFF9F1C);
  static const violet = Color(0xFFB79CFF);
  static const muted = Color(0xFF5C5C5C);

  /// Colores que rotan entre las cabeceras de cada liga.
  static const leagueAccents = [sky, pink, orange, violet, pitch, yellowCard];

  static Color accentFor(int seed) =>
      leagueAccents[seed.abs() % leagueAccents.length];
}

abstract final class NeoSizes {
  static const border = 3.0;
  static const shadow = 5.0;
  static const radius = 4.0;
}

abstract final class NeoText {
  static const display = 'ArchivoBlack';
  static const body = 'SpaceGrotesk';

  /// Titulares gruesos (Archivo Black).
  static TextStyle heading(double size, {Color color = NeoColors.ink}) =>
      TextStyle(
        fontFamily: display,
        fontSize: size,
        color: color,
        height: 1.05,
        letterSpacing: 0.2,
      );

  /// Texto de cuerpo (Space Grotesk, fuente variable).
  static TextStyle label(
    double size, {
    int weight = 600,
    Color color = NeoColors.ink,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: body,
    fontSize: size,
    color: color,
    fontWeight: FontWeight.values[((weight ~/ 100) - 1).clamp(0, 8)],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    letterSpacing: letterSpacing,
  );
}

const _neoBorder = BorderSide(color: NeoColors.ink, width: NeoSizes.border);

ThemeData buildNeoTheme() {
  const scheme = ColorScheme.light(
    primary: NeoColors.ink,
    onPrimary: NeoColors.yellowCard,
    secondary: NeoColors.pitch,
    onSecondary: NeoColors.ink,
    surface: NeoColors.white,
    onSurface: NeoColors.ink,
    error: NeoColors.redCard,
    onError: NeoColors.ink,
  );

  final shape = RoundedRectangleBorder(
    side: _neoBorder,
    borderRadius: BorderRadius.circular(NeoSizes.radius),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: NeoColors.paper,
    fontFamily: NeoText.body,
    splashFactory: NoSplash.splashFactory,
    textTheme: TextTheme(
      bodyMedium: NeoText.label(14, weight: 500),
      bodyLarge: NeoText.label(16, weight: 500),
      titleMedium: NeoText.label(16, weight: 700),
      labelLarge: NeoText.label(14, weight: 700),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: NeoColors.ink,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: NeoColors.paper,
      headerBackgroundColor: NeoColors.yellowCard,
      headerForegroundColor: NeoColors.ink,
      headerHeadlineStyle: NeoText.heading(28),
      headerHelpStyle: NeoText.label(13, weight: 700, letterSpacing: 1.5),
      weekdayStyle: NeoText.label(13, weight: 700),
      dayStyle: NeoText.label(14, weight: 600),
      yearStyle: NeoText.label(14, weight: 600),
      shape: shape,
      elevation: 0,
      dividerColor: NeoColors.ink,
      surfaceTintColor: Colors.transparent,
      todayBorder: _neoBorder.copyWith(width: 2),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? NeoColors.yellowCard
            : NeoColors.ink,
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return NeoColors.ink.withValues(alpha: 0.25);
        }
        if (states.contains(WidgetState.selected)) return NeoColors.yellowCard;
        return NeoColors.ink;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? NeoColors.ink : null,
      ),
      dayShape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
      cancelButtonStyle: TextButton.styleFrom(
        foregroundColor: NeoColors.ink,
        textStyle: NeoText.label(14, weight: 700, letterSpacing: 1),
      ),
      confirmButtonStyle: TextButton.styleFrom(
        foregroundColor: NeoColors.ink,
        backgroundColor: NeoColors.pitch,
        shape: shape.copyWith(side: _neoBorder.copyWith(width: 2)),
        textStyle: NeoText.label(14, weight: 700, letterSpacing: 1),
      ),
    ),
  );
}
