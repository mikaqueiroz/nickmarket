import 'package:flutter/material.dart';

class UserSettings {
  const UserSettings({required this.themeMode, required this.priceAlertsEnabled});

  final ThemeMode themeMode;
  final bool priceAlertsEnabled;

  static const defaults = UserSettings(themeMode: ThemeMode.system, priceAlertsEnabled: true);
}
