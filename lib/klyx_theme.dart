// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KlyxThemeSettings {
  static const storageKey = 'klyx.theme.v1';
  static final selected = ValueNotifier<ThemeMode>(ThemeMode.light);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    selected.value = ThemeMode.values.firstWhere(
      (mode) => mode.name == prefs.getString(storageKey),
      orElse: () => ThemeMode.light,
    );
  }

  static Future<void> setMode(ThemeMode mode) async {
    selected.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, mode.name);
  }
}

class KlyxPalette {
  const KlyxPalette(this.dark);
  final bool dark;
  static KlyxPalette of(BuildContext context) =>
      KlyxPalette(Theme.of(context).brightness == Brightness.dark);
  Color get background =>
      dark ? const Color(0xff0e182a) : const Color(0xfff1f6ff);
  Color get panel => dark ? const Color(0xff17263c) : Colors.white;
  Color get row => dark ? const Color(0xff20334d) : const Color(0xfff0f7ff);
  Color get border => dark ? const Color(0xff344b67) : const Color(0xffdce9fa);
  Color get text => dark ? const Color(0xffe7f0ff) : const Color(0xff14335c);
  Color get muted => dark ? const Color(0xffa9bed9) : const Color(0xff657f9e);
  Color get accent => dark ? const Color(0xff72b8ff) : const Color(0xff057af5);
  Color get cyan => dark ? const Color(0xff6ed9f5) : const Color(0xff007eb9);
  Color get success => dark ? const Color(0xff70e5bb) : const Color(0xff137e59);
  Color get warning => dark ? const Color(0xffffd17b) : const Color(0xff946017);
  Color get danger => dark ? const Color(0xffffa5b1) : const Color(0xffa52e49);
  Color get dangerSurface =>
      dark ? const Color(0xff382633) : const Color(0xfffff1f3);
  Color get selected =>
      dark ? const Color(0xff243e5d) : const Color(0xffeaf5ff);
}
