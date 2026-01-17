
import 'package:get/get.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/refresh_token_manager.dart';

void externalServiceDI() {
  // Initialize other external services here
  Get.put(AppPigeon(
    RefreshTokenManager(ApiEndpoints.refreshToken),
    baseUrl: ApiEndpoints.baseUrl,
  ));
}