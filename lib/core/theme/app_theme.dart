import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class AppTheme {
  AppTheme._();

  static const double borderRadius = 0.75;
  static const String headingFontFamily = 'SpaceGrotesk';
  static const String bodyFontFamily = 'Poppins';
  static Typography get typography {
    final defaultTypography = Typography.geist();

    TextStyle heading(TextStyle style) =>
        style.copyWith(fontFamily: headingFontFamily);

    TextStyle body(TextStyle style) =>
        style.copyWith(fontFamily: bodyFontFamily);

    return defaultTypography.copyWith(
      sans: () => body(defaultTypography.sans),
      base: () => body(defaultTypography.base),
      p: () => body(defaultTypography.p),
      small: () => body(defaultTypography.small),

      h1: () => heading(defaultTypography.h1),
      h2: () => heading(defaultTypography.h2),
      h3: () => heading(defaultTypography.h3),
      h4: () => heading(defaultTypography.h4),
    );
  }

  static ThemeData get light => ThemeData(
    colorScheme: ColorSchemes.lightZinc,
    radius: borderRadius,
    typography: typography,
  );

  static ThemeData get dark => ThemeData(
    colorScheme: ColorSchemes.darkZinc,
    radius: borderRadius,
    typography: typography,
  );

  // Headings -> Poppins
  static TextStyle headingLarge(BuildContext context) {
    final base = Theme.of(context).typography.h2;
    return base.copyWith(fontFamily: headingFontFamily, package: null);
  }

  static TextStyle headingMedium(BuildContext context) {
    final base = Theme.of(context).typography.h3;
    return base.copyWith(fontFamily: headingFontFamily);
  }

  static TextStyle headingSmall(BuildContext context) {
    final base = Theme.of(context).typography.h4;
    return base.copyWith(fontFamily: headingFontFamily, inherit: false);
  }

  // Normal / UI text -> Inter
  static TextStyle body(BuildContext context) {
    final base = Theme.of(context).typography.p;
    return base.copyWith(fontFamily: bodyFontFamily);
  }

  static TextStyle bodyMedium(BuildContext context) {
    final base = Theme.of(context).typography.p;
    return base.copyWith(fontFamily: bodyFontFamily);
  }

  static TextStyle caption(BuildContext context) {
    final base = Theme.of(context).typography.small;
    return base.copyWith(fontFamily: bodyFontFamily);
  }
}
