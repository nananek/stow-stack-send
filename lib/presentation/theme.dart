import 'package:material_ui/material_ui.dart';

/// 紙面（paper）系のトークン。quagent の web-design 規約のベースパレット。
///
/// `~/.config/quagent/skills/web-design` の規約どおり、明るい面・1 色のアクセント・
/// 1px の罫線で階層を作る。影とグラデーションは使わない。
abstract final class AppColors {
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFAF9F6);
  static const surfaceWarm = Color(0xFFF3EFE7);
  static const paper = Color(0xFFFFFFFF);
  static const line = Color(0xFFE2DCD1);
  static const foreground = Color(0xFF1F1D1A);
  static const muted = Color(0xFF5F5A52);
  static const accent = Color(0xFF2F5D50);
  static const onAccent = Color(0xFFFFFFFF);
  static const danger = Color(0xFFA33A32);
  static const ok = Color(0xFF2F6B45);
}

/// 角丸。紙面系は影ではなく 1px 罫線と浅い角丸で面を分ける。
abstract final class AppRadius {
  static const card = 6.0;

  /// 丸いもの（アバター、タップ領域のハイライト）。
  static const pill = 999.0;
}

/// 4/8 の倍数で統一する。
abstract final class AppSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
}

const _radius = BorderRadius.all(Radius.circular(AppRadius.card));

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    surface: AppColors.background,
    onSurface: AppColors.foreground,
    error: AppColors.danger,
    onError: AppColors.onAccent,
    outline: AppColors.line,
  );

  const body = TextStyle(
    fontSize: 16,
    height: 1.6,
    color: AppColors.foreground,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    dividerColor: AppColors.line,
    splashFactory: NoSplash.splashFactory,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: AppColors.foreground,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: AppColors.foreground,
      ),
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.foreground,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.foreground,
      ),
      shape: Border(bottom: BorderSide(color: AppColors.line)),
      iconTheme: IconThemeData(color: AppColors.foreground),
      actionsIconTheme: IconThemeData(color: AppColors.foreground),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.foreground,
      textColor: AppColors.foreground,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpace.s4,
        vertical: AppSpace.s2,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: _radius,
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: _radius,
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: _radius,
        borderSide: BorderSide(color: AppColors.accent, width: 2),
      ),
      labelStyle: TextStyle(fontSize: 14, color: AppColors.muted),
      hintStyle: TextStyle(fontSize: 16, color: AppColors.muted),
      filled: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: _radius),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: BorderSide(color: AppColors.line),
      ),
      textStyle: TextStyle(fontSize: 16, color: AppColors.foreground),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: BorderSide(color: AppColors.line),
      ),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.foreground,
      ),
      contentTextStyle: TextStyle(
        fontSize: 16,
        height: 1.6,
        color: AppColors.foreground,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
        side: BorderSide(color: AppColors.line),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.onAccent
            : AppColors.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.surface,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.line),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.foreground,
      contentTextStyle: TextStyle(fontSize: 16, color: AppColors.onAccent),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
    ),
  );
}
