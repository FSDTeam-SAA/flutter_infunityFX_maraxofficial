import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/app_translations.dart';

void main() {
  testWidgets('renders translated French interface text', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('fr'),
        fallbackLocale: const Locale('en'),
        home: Scaffold(body: Builder(builder: (_) => Text('Login'.tr))),
      ),
    );

    expect(find.text('Se connecter'), findsOneWidget);
  });
}
