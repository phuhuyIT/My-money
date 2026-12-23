import 'package:material_ui/material_ui.dart';

class AppColors {
  static const primary = Color(0xFF0F766E); // Deep Teal
  static const secondary = Color(0xFF0EA5E9);
  static const income = Color(0xFF16A34A);
  static const incomeLight = Color(0xFFDCFCE7);
  static const incomeDark = Color(0xFF14532D);
  static const expense = Color(0xFFDC2626);
  static const expenseLight = Color(0xFFFEE2E2);
  static const expenseDark = Color(0xFF7F1D1D);
  static const transfer = Color(0xFF2563EB);
  static const transferLight = Color(0xFFDBEAFE);
  static const transferDark = Color(0xFF1E3A8A);
  static const warning = Color(0xFFD97706);
  static const warningLight = Color(0xFFFEF3C7);
}

class AppTheme {
  static const _tabularFigures = [FontFeature.tabularFigures()];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: const Color(0xFFF8FAFC),
    );
    return _baseTheme(scheme, scaffoldBg: const Color(0xFFF4F6F8));
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2DD4BF),
      brightness: Brightness.dark,
    );
    return _baseTheme(scheme, scaffoldBg: const Color(0xFF0F1419));
  }

  static ThemeData _baseTheme(ColorScheme scheme, {required Color scaffoldBg}) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      textTheme: base.textTheme.apply(
        fontFamilyFallback: const ['Roboto', 'Noto Sans'],
      ),
    );
  }

  static TextStyle moneyStyle(
    BuildContext context, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      fontFeatures: _tabularFigures,
    );
  }
}
