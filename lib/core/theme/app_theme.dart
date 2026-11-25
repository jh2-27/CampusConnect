import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AppTheme {
  AppTheme._();

  static const double borderRadius = 0.75;

  static ShadTextTheme get textTheme {
    final defaultTextTheme = ShadTextTheme();

    TextStyle heading(TextStyle style) =>
        GoogleFonts.spaceGrotesk(textStyle: style);

    TextStyle body(TextStyle style) => GoogleFonts.poppins(textStyle: style);

    return defaultTextTheme.copyWith(
      // Headings -> Space Grotesk
      h1Large: heading(defaultTextTheme.h1Large),
      h1: heading(defaultTextTheme.h1),
      h2: heading(defaultTextTheme.h2),
      h3: heading(defaultTextTheme.h3),
      h4: heading(defaultTextTheme.h4),

      // Body text -> Poppins
      p: body(defaultTextTheme.p),
      blockquote: body(defaultTextTheme.blockquote),
      table: body(defaultTextTheme.table),
      list: body(defaultTextTheme.list),
      lead: body(defaultTextTheme.lead),
      large: body(defaultTextTheme.large),
      small: body(defaultTextTheme.small),
      muted: body(defaultTextTheme.muted),
    );
  }

  static ShadThemeData get light => ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadZincColorScheme.light(),
    radius: BorderRadius.circular(borderRadius),
    textTheme: textTheme,
    outlineButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    primaryButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    secondaryButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    inputTheme: ShadInputTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
        secondaryFocusedBorder: ShadBorder(
          radius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    ),
  );

  static ShadThemeData get dark => ShadThemeData(
    brightness: Brightness.dark,
    colorScheme: const ShadZincColorScheme.dark(),
    radius: BorderRadius.circular(borderRadius),
    textTheme: textTheme,
    outlineButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    primaryButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    secondaryButtonTheme: ShadButtonTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    inputTheme: ShadInputTheme(
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
        secondaryFocusedBorder: ShadBorder(
          radius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    ),
  );

  // Headings -> Space Grotesk

  static TextStyle headingLarge(BuildContext context) {
    return ShadTheme.of(context).textTheme.h2;
  }

  static TextStyle headingMedium(BuildContext context) {
    return ShadTheme.of(context).textTheme.h3;
  }

  static TextStyle headingSmall(BuildContext context) {
    return ShadTheme.of(context).textTheme.h4;
  }

  // Normal / UI text -> Poppins

  static TextStyle body(BuildContext context) {
    return ShadTheme.of(context).textTheme.p;
  }

  static TextStyle bodyMedium(BuildContext context) {
    return ShadTheme.of(context).textTheme.large;
  }

  static TextStyle caption(BuildContext context) {
    return ShadTheme.of(context).textTheme.small;
  }
}
