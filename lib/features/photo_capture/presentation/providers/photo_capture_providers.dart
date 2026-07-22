import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/text_recognition_service.dart';

final textRecognitionServiceProvider = Provider<TextRecognitionService>((ref) {
  final service = TextRecognitionService();
  ref.onDispose(service.dispose);
  return service;
});
