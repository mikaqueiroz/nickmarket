import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';

const _themeModeNames = {ThemeMode.system: 'system', ThemeMode.light: 'light', ThemeMode.dark: 'dark'};

ThemeMode _themeModeFromString(String? value) {
  return _themeModeNames.entries.firstWhere((e) => e.value == value, orElse: () => _themeModeNames.entries.first).key;
}

/// Documento único (não uma coleção) — não precisa de Model/`fromDoc(doc.id)`
/// como as outras features: são só 2 campos escalares num path fixo.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('users').doc(uid).collection('settings').doc('preferences');

  @override
  Stream<UserSettings> watchSettings(String uid) {
    return _doc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return UserSettings.defaults;
      return UserSettings(
        themeMode: _themeModeFromString(data['themeMode'] as String?),
        priceAlertsEnabled: data['priceAlertsEnabled'] as bool? ?? true,
      );
    });
  }

  @override
  Future<Result<void>> updateThemeMode(String uid, ThemeMode mode) async {
    try {
      await _doc(uid).set({'themeMode': _themeModeNames[mode]}, SetOptions(merge: true));
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao salvar preferência de tema.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> updatePriceAlertsEnabled(String uid, bool enabled) async {
    try {
      await _doc(uid).set({'priceAlertsEnabled': enabled}, SetOptions(merge: true));
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao salvar preferência de notificações.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
