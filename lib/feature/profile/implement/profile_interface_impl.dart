import 'package:dartz/dartz.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/interface/profile_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/profile_response_model.dart';

final class ProfileInterfaceImpl extends ProfileInterface {
  final AppPigeon appPigeon;

  ProfileInterfaceImpl({required this.appPigeon});

  @override
  Future<Either<DataCRUDFailure, Success<ProfileData>>> fetchProfile() async {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.get(ApiEndpoints.getCurrentProfile);
        final responseBody = response.data is Map
            ? Map<String, dynamic>.from(response.data)
            : <String, dynamic>{};
        final responseData = responseBody['data'];
        final payload = responseData is Map
            ? Map<String, dynamic>.from(responseData)
            : responseBody;
        final profile = ProfileData.fromJson(payload);

        return Success<ProfileData>(
          message: responseBody['message']?.toString() ?? 'Profile fetched',
          data: profile,
        );
      },
    );
  }
}
