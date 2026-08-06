import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'language_controller.dart';

class LanguageSelectorButton extends StatelessWidget {
  const LanguageSelectorButton({
    super.key,
    this.onChanged,
    this.iconColor = Colors.white,
  });

  final Future<void> Function(String languageCode)? onChanged;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LanguageController>();
    return Obx(
      () => PopupMenuButton<String>(
        initialValue: controller.languageCode,
        tooltip: 'Choose Language'.tr,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, color: iconColor),
              const SizedBox(width: 5),
              Text(
                controller.languageCode.toUpperCase(),
                style: TextStyle(
                  color: iconColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        onSelected: (languageCode) async {
          await controller.changeLanguage(languageCode);
          await onChanged?.call(languageCode);
        },
        itemBuilder: (context) => [
          CheckedPopupMenuItem<String>(
            value: 'en',
            checked: controller.languageCode == 'en',
            child: Text('English'.tr),
          ),
          CheckedPopupMenuItem<String>(
            value: 'fr',
            checked: controller.languageCode == 'fr',
            child: Text('French'.tr),
          ),
        ],
      ),
    );
  }
}
