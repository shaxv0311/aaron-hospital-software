// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const configuredUrl = String.fromEnvironment('SERVER_URL');
const teal = Color(0xff006763);
const surface = Color(0xfff6faf9);
final theme = ThemeData(
  fontFamily: 'Inter',
  dividerColor: const Color(0xffbcc9c7),
  visualDensity: VisualDensity.compact,
  textTheme: const TextTheme(
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14, color: Color(0xff171d1c)),
    bodySmall: TextStyle(fontSize: 12, color: Color(0xff3d4948)),
  ),
  listTileTheme: const ListTileThemeData(
    iconColor: Color(0xff3d4948),
    minTileHeight: 48,
    minLeadingWidth: 22,
    horizontalTitleGap: 12,
  ),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(iconSize: 19, minimumSize: const Size(36, 36)),
  ),
  dataTableTheme: const DataTableThemeData(
    headingRowHeight: 44,
    dataRowMinHeight: 48,
    dataRowMaxHeight: 56,
    horizontalMargin: 16,
    headingTextStyle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xff3d4948),
    ),
    dataTextStyle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 13,
      color: Color(0xff171d1c),
    ),
  ),
  expansionTileTheme: const ExpansionTileThemeData(
    backgroundColor: Colors.white,
    collapsedBackgroundColor: Color(0xfff0f5f3),
    iconColor: teal,
    collapsedIconColor: teal,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    collapsedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  ),
  dialogTheme: const DialogThemeData(
    actionsPadding: EdgeInsets.fromLTRB(20, 8, 20, 18),
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: Color(0xffd8e5e3)),
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
  ),
  appBarTheme: const AppBarTheme(
    toolbarHeight: 64,
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    elevation: 0,
    shadowColor: Colors.transparent,
    titleTextStyle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 20,
      color: Color(0xff171d1c),
      fontWeight: FontWeight.w600,
    ),
  ),
  colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
  scaffoldBackgroundColor: surface,
  inputDecorationTheme: const InputDecorationTheme(
    isDense: true,
    errorMaxLines: 3,
    errorStyle: TextStyle(fontSize: 12, height: 1.3),

    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    hintStyle: TextStyle(fontSize: 13, color: Color(0xff607572)),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: teal, width: 1.5),
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffcadad7)),
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffcadad7)),
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: teal,
    linearMinHeight: 3,
  ),
  dropdownMenuTheme: const DropdownMenuThemeData(
    menuStyle: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(Colors.white),
      elevation: WidgetStatePropertyAll(4),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(100, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(minimumSize: const Size(100, 44)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(100, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    ),
  ),
);
