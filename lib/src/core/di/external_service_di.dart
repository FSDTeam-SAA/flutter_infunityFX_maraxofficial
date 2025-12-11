import 'package:get/get.dart';

import '../constants/api_endpoints.dart';
import '../services/app_pigeon/app_pigeon.dart';
import '../services/app_pigeon/refresh_token_manager.dart';

void externalServiceDI() {
  // Initialize other external services here
  Get.put(AppPigeon(
    RefreshTokenManager(ApiEndpoints.refreshToken),
    baseUrl: ApiEndpoints.baseUrl,
  ));
}