import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(firestoreProvider));
});

final userSettingsProvider = StreamProvider.family<UserSettings, String>((ref, uid) {
  return ref.watch(settingsRepositoryProvider).watchSettings(uid);
});
