import 'package:get/get.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/auth/implement/auth_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/auth/interface/auth_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/implement/profile_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/interface/profile_interface.dart';

void initInterfaces() {
  Get.put<AuthInterface>(
    AuthInterfaceImpl(appPigeon: Get.find<AppPigeon>()),
  );
  Get.put<ProfileInterface>(
    ProfileInterfaceImpl(appPigeon: Get.find<AppPigeon>()),
  );
}
