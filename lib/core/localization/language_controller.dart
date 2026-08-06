import 'dart:ui';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class LanguageController extends GetxController {
  LanguageController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String storageKey = 'app_language';
  static const Set<String> supportedLanguageCodes = {'en', 'fr'};

  final FlutterSecureStorage _storage;
  final RxString _languageCode = 'en'.obs;

  String get languageCode => _languageCode.value;
  Locale get locale => Locale(languageCode);

  Future<void> init() async {
    final savedLanguage = await _storage.read(key: storageKey);
    _languageCode.value = _normalize(savedLanguage);
  }

  Future<void> changeLanguage(String languageCode) async {
    final normalized = _normalize(languageCode);
    if (_languageCode.value == normalized) return;

    _languageCode.value = normalized;
    await _storage.write(key: storageKey, value: normalized);
    await Get.updateLocale(Locale(normalized));
  }

  Future<void> useProfileLanguage(String? languageCode) async {
    if (languageCode == null ||
        !supportedLanguageCodes.contains(languageCode.toLowerCase())) {
      return;
    }
    await changeLanguage(languageCode);
  }

  String _normalize(String? languageCode) {
    final normalized = languageCode?.trim().toLowerCase().split('-').first;
    return supportedLanguageCodes.contains(normalized) ? normalized! : 'en';
  }
}
