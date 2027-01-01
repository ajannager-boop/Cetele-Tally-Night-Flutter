import 'package:material_ui/material_ui.dart';

abstract final class BrandColors {
  static const green = Color(0xFF096526);
  static const deepGreen = Color(0xFF052E14);
  static const night = Color(0xFF06130B);
  static const gold = Color(0xFFF2C14E);
  static const cream = Color(0xFFFFF3E0);
  static const tea = Color(0xFF7A1E0E);
  static const teaLight = Color(0xFFE07A4A);
  static const mint = Color(0xFF7FD6A4);
}

abstract final class BrandRadii {
  static const xs = Radius.circular(10);
  static const small = Radius.circular(14);
  static const medium = Radius.circular(20);
  static const large = Radius.circular(28);
  static const extraLarge = Radius.circular(36);
  static const card = Radius.circular(26);
}

abstract final class AppTheme {
  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: _darkScheme,
    scaffoldBackgroundColor: BrandColors.night,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(BrandRadii.card)),
    ),
    // Android dialogMaxWidth: dialoglar tablette 560dp'yi aşmaz.
    dialogTheme: const DialogThemeData(
      constraints: BoxConstraints(maxWidth: 560),
    ),
    chipTheme: _chipTheme,
    inputDecorationTheme: _inputDecorationTheme,
    filledButtonTheme: _filledButtonTheme,
    outlinedButtonTheme: _outlinedButtonTheme,
    textButtonTheme: _textButtonTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    iconButtonTheme: _iconButtonTheme,
    snackBarTheme: _snackBarTheme,
    textTheme: _darkTextTheme,
  );

  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: _lightScheme,
    scaffoldBackgroundColor: Color(0xFFF7F3E8),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(BrandRadii.card)),
    ),
    dialogTheme: const DialogThemeData(
      constraints: BoxConstraints(maxWidth: 560),
    ),
    chipTheme: _chipTheme,
    inputDecorationTheme: _inputDecorationTheme,
    filledButtonTheme: _filledButtonTheme,
    outlinedButtonTheme: _outlinedButtonTheme,
    textButtonTheme: _textButtonTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    iconButtonTheme: _iconButtonTheme,
    snackBarTheme: _snackBarTheme,
    textTheme: _lightTextTheme,
  );

  /// Dokunma hedefleri en az 48dp (Android erişilebilirlik kılavuzu):
  /// Material varsayılanı butonlarda 40dp yükseklik, ikon butonlarında
  /// 40x40 veriyordu; görsel dil aynı, alan büyür.
  static final _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
  );
  static final _outlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
  );
  static final _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
  );
  static final _elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(minimumSize: const Size(48, 48)),
  );
  static final _iconButtonTheme = IconButtonThemeData(
    style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
  );

  /// Snackbar yüzer, tam genişlik bar olup alttaki düğmeyi kapatmaz;
  /// kuyruk ve ekranlar arası taşıma showBrandSnackBar + navigasyon
  /// gözlemcisiyle engellenir.
  static const _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    showCloseIcon: true,
    insetPadding: EdgeInsets.fromLTRB(16, 8, 16, 16),
  );

  /// Kalan Material çipleri (InputChip/ActionChip) de hap biçimli ve
  /// ✓ işaretsiz olur; seçim çipleri BrandChip bileşenini kullanır.
  static const _chipTheme = ChipThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(50)),
    ),
    showCheckmark: false,
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    labelPadding: EdgeInsets.symmetric(horizontal: 6),
  );

  /// Android OutlinedTextField paritesi: çerçeveli, radius 14.
  static const _inputDecorationTheme = InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
  );

  static const _darkScheme = ColorScheme.dark(
    primary: BrandColors.gold,
    onPrimary: Color(0xFF2E1F00),
    primaryContainer: Color(0xFF14532D),
    onPrimaryContainer: Color(0xFFD9F2DF),
    secondary: BrandColors.mint,
    onSecondary: Color(0xFF06301B),
    secondaryContainer: Color(0xFF0E3D24),
    onSecondaryContainer: Color(0xFFCDEED8),
    tertiary: Color(0xFFFFB59A),
    onTertiary: Color(0xFF4A1608),
    tertiaryContainer: Color(0xFF6E2A16),
    onTertiaryContainer: Color(0xFFFFDCC9),
    error: Color(0xFFFFB4A8),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF0B1F12),
    onSurface: BrandColors.cream,
    surfaceContainerLowest: Color(0xFF040D07),
    surfaceContainerLow: Color(0xFF0D2114),
    surfaceContainer: Color(0xFF122A1A),
    surfaceContainerHigh: Color(0xFF183622),
    surfaceContainerHighest: Color(0xFF20422B),
    onSurfaceVariant: Color(0xFFB9CDBD),
    outline: Color(0xFF7E9684),
    outlineVariant: Color(0xFF2C4634),
    scrim: Colors.black,
    inverseSurface: BrandColors.cream,
    onInverseSurface: Color(0xFF10251A),
    inversePrimary: BrandColors.green,
    surfaceDim: Color(0xFF08170E),
    surfaceBright: Color(0xFF17301F),
  );

  static const _lightScheme = ColorScheme.light(
    primary: BrandColors.green,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFCDEED8),
    onPrimaryContainer: Color(0xFF06301B),
    secondary: Color(0xFF8F6B14),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF7E3B0),
    onSecondaryContainer: Color(0xFF4A3703),
    tertiary: Color(0xFFB5502E),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFFFD9C7),
    onTertiaryContainer: Color(0xFF5A1E08),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFFCF4),
    onSurface: Color(0xFF10251A),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF2EDDD),
    surfaceContainer: Color(0xFFEBE4D2),
    surfaceContainerHigh: Color(0xFFE4DCC6),
    surfaceContainerHighest: Color(0xFFDCD2B8),
    onSurfaceVariant: Color(0xFF44543F),
    outline: Color(0xFF74846E),
    outlineVariant: Color(0xFFC3CFBB),
    scrim: Colors.black,
    inverseSurface: Color(0xFF17301F),
    onInverseSurface: BrandColors.cream,
    inversePrimary: BrandColors.mint,
    surfaceDim: Color(0xFFE2DCCB),
    surfaceBright: Color(0xFFFFFCF4),
  );

  /// Android Type.kt birebir: başlıklar serif kalın, gövde sans;
  /// titleLarge sans kalın 20, titleSmall yarı kalın 14.
  static const _darkTextTheme = TextTheme(
    displayLarge: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 44,
        height: 48 / 44),
    displayMedium: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 36,
        height: 40 / 36),
    displaySmall: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 30,
        height: 34 / 30),
    headlineLarge: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 28,
        height: 32 / 28),
    headlineMedium: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 28 / 24),
    headlineSmall: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        fontSize: 21,
        height: 26 / 21),
    titleLarge:
        TextStyle(fontWeight: FontWeight.w700, fontSize: 20, height: 25 / 20),
    titleMedium:
        TextStyle(fontWeight: FontWeight.w600, fontSize: 16, height: 21 / 16),
    titleSmall:
        TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 18 / 14),
    bodyLarge: TextStyle(fontSize: 16, height: 23 / 16),
    bodyMedium: TextStyle(fontSize: 14, height: 20 / 14),
    bodySmall: TextStyle(fontSize: 12, height: 16 / 12),
    labelLarge:
        TextStyle(fontWeight: FontWeight.w700, fontSize: 14, height: 18 / 14),
    labelMedium:
        TextStyle(fontWeight: FontWeight.w600, fontSize: 12, height: 16 / 12),
    labelSmall: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: .6),
  );

  static const _lightTextTheme = _darkTextTheme;
}
