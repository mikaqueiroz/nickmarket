import 'package:flutter/material.dart';

import '../../../../core/error/result.dart';
import '../entities/user_settings.dart';

abstract class SettingsRepository {
  Stream<UserSettings> watchSettings(String uid);

  Future<Result<void>> updateThemeMode(String uid, ThemeMode mode);

  Future<Result<void>> updatePriceAlertsEnabled(String uid, bool enabled);
}
