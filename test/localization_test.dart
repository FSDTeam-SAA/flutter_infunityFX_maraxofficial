import 'package:flutter_test/flutter_test.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/app_translations.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/language_controller.dart';

void main() {
  test('English and French locales are registered', () {
    final translations = AppTranslations().keys;

    expect(translations, contains('en'));
    expect(translations, contains('fr'));
    expect(LanguageController.supportedLanguageCodes, {'en', 'fr'});
  });

  test('critical French translations are available', () {
    final french = AppTranslations().keys['fr']!;

    expect(french['Language'], 'Langue');
    expect(french['Login'], 'Se connecter');
    expect(french['Choose Your Subscription Plan'], isNotEmpty);
    expect(french['Could not update language. Please try again.'], isNotEmpty);
  });
}
