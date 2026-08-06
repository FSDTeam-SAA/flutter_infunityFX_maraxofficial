import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/language_controller.dart';
import 'package:get/get.dart';
import '../interface/auth_interface.dart';
import '../model/forget_password_request_model.dart';
import '../model/login_request_model.dart';
import '../model/logout_request_model.dart';
import '../model/register_request_model.dart';
import '../model/reset_password_request_model.dart';
import '../model/change_password_request_model.dart';
import '../model/verify_email_request_model.dart';
import '../model/verify_email_register_request_model.dart';

final class AuthInterfaceImpl extends AuthInterface {
  final AppPigeon appPigeon;

  AuthInterfaceImpl({required this.appPigeon});

  ///{signup}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> register({
    required RegisterRequest param,
  }) async {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.post(
          ApiEndpoints.signup,
          data: param.toJson(),
        );
        final authPayload = _parseAuthPayload(response.data);

        if (authPayload.accessToken.isNotEmpty) {
          await appPigeon.saveNewAuth(
            saveAuthParams: SaveNewAuthParams(
              accessToken: authPayload.accessToken,
              refreshToken: authPayload.refreshToken,
              data: authPayload.userData,
              uid: authPayload.userId.isNotEmpty ? authPayload.userId : null,
            ),
          );
          await _syncLanguage(authPayload.userData);
        }

        return Success(
          message: 'Register Successfuly'.tr,
          data: 'Successful Register.'.tr,
        );
      },
    );
  }

  ///{logout}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> logout({
    required LogoutRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        try {
          await appPigeon.post(ApiEndpoints.logout, data: param.toJson());
        } finally {
          await appPigeon.logOut();
        }
        return Success(message: 'Logout Succesfuly'.tr, data: "Logged out".tr);
      },
    );
  }

  // @override
  // Stream<AuthStatus> authStream() {
  //   return appPigeon.authStream;
  // }

  @override
  Future<Either<DataCRUDFailure, Success<String>>> login({
    required LoginRequestModel param,
  }) async {
    try {
      final response = await appPigeon.post(
        ApiEndpoints.login,
        data: param.toJson(),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        final errorMessage = response.data is Map
            ? response.data['message']?.toString() ?? 'Login failed'.tr
            : 'Login failed'.tr;
        return Left(
          DataCRUDFailure(
            failure: Failure.dioFailure,
            fullError: errorMessage,
            uiMessage: errorMessage,
          ),
        );
      }

      final authPayload = _parseAuthPayload(response.data);

      if (authPayload.accessToken.isEmpty) {
        return Left(
          DataCRUDFailure(
            failure: Failure.dioFailure,
            fullError: 'Invalid token data',
            uiMessage: 'Authentication failed. Please try again.'.tr,
          ),
        );
      }

      // Save tokens directly using AppPigeon service
      await appPigeon.saveNewAuth(
        saveAuthParams: SaveNewAuthParams(
          accessToken: authPayload.accessToken,
          refreshToken: authPayload.refreshToken,
          data: authPayload.userData,
          uid: authPayload.userId.isNotEmpty ? authPayload.userId : null,
        ),
      );
      await _syncLanguage(authPayload.userData);

      return Right(Success(data: authPayload.role));
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final responseData = e.response?.data;
      final message = responseData is Map && responseData['message'] != null
          ? responseData['message'].toString()
          : e.message ?? 'Login failed'.tr;
      return Left(
        DataCRUDFailure(
          failure: statusCode == 403 ? Failure.forbidden : Failure.dioFailure,
          fullError: message,
          uiMessage: message,
        ),
      );
    } catch (e) {
      return Left(
        DataCRUDFailure(
          failure: Failure.dioFailure,
          fullError: e.toString(),
          uiMessage: 'An error occurred. Please try again.'.tr,
        ),
      );
    }
  }

  ///{Forget Password}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> forgetPassword({
    required ForgetPasswordRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        await appPigeon.post(ApiEndpoints.forgetPassword, data: param.toJson());
        return Success(message: 'OTP send to your mail'.tr, data: '');
      },
    );
  }

  ///{Verify Email}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> verifyEmail({
    required VerifyEmailRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.post(
          ApiEndpoints.verifyEmail,
          data: param.toJson(),
        );
        final data = response.data['data'];
        String userId = '';
        if (data is Map) {
          if (data['userId'] != null) {
            userId = data['userId'].toString();
          } else if (data['user'] is Map && data['user']['id'] != null) {
            userId = data['user']['id'].toString();
          } else if (data['user'] is Map && data['user']['_id'] != null) {
            userId = data['user']['_id'].toString();
          }
        }
        return Success(message: 'Email verified successfully'.tr, data: userId);
      },
    );
  }

  ///{Verify Register Email}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> verifyRegisterEmail({
    required VerifyEmailRegisterRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        await appPigeon.post(ApiEndpoints.verifyEmail, data: param.toJson());
        return Success(message: 'Email verified successfully'.tr, data: '');
      },
    );
  }

  ///{Reset Password}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> resetPassword({
    required ResetPasswordRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        await appPigeon.post(ApiEndpoints.resetPassword, data: param.toJson());
        return Success(message: 'Password reset successfully'.tr, data: '');
      },
    );
  }

  ///{Change Password}
  @override
  Future<Either<DataCRUDFailure, Success<String>>> changePassword({
    required ChangePasswordRequestModel param,
  }) async {
    return await asyncTryCatch(
      tryFunc: () async {
        await appPigeon.post(ApiEndpoints.changePassword, data: param.toJson());
        return Success(message: 'Password changed successfully'.tr, data: '');
      },
    );
  }

  _AuthPayload _parseAuthPayload(dynamic responseData) {
    final responseBody = responseData is Map
        ? Map<String, dynamic>.from(responseData)
        : <String, dynamic>{};
    final data = responseBody['data'];
    final payload = data is Map
        ? Map<String, dynamic>.from(data)
        : responseBody;
    final user = payload['user'];
    final userData = user is Map
        ? Map<String, dynamic>.from(user)
        : <String, dynamic>{};
    final mergedUserData = <String, dynamic>{...payload, ...userData};

    final accessToken = _pickFirstString([
      payload['accessToken'],
      payload['access_token'],
      payload['token'],
      responseBody['accessToken'],
      responseBody['access_token'],
      responseBody['token'],
    ]);
    final refreshToken = _pickFirstString([
      payload['refreshToken'],
      payload['refresh_token'],
      responseBody['refreshToken'],
      responseBody['refresh_token'],
    ]);

    return _AuthPayload(
      accessToken: accessToken,
      refreshToken: refreshToken.isNotEmpty ? refreshToken : accessToken,
      userId: _pickFirstString([
        mergedUserData['id'],
        mergedUserData['_id'],
        payload['userId'],
        payload['uid'],
        responseBody['userId'],
        responseBody['uid'],
      ]),
      role: _pickFirstString([
        mergedUserData['role'],
        payload['role'],
        responseBody['role'],
      ]),
      userData: mergedUserData,
    );
  }

  String _pickFirstString(List<dynamic> values) {
    for (final value in values) {
      final stringValue = value?.toString().trim() ?? '';
      if (stringValue.isNotEmpty) {
        return stringValue;
      }
    }
    return '';
  }

  Future<void> _syncLanguage(Map<String, dynamic> userData) async {
    if (!Get.isRegistered<LanguageController>()) return;
    await Get.find<LanguageController>().useProfileLanguage(
      userData['language']?.toString(),
    );
  }
}

class _AuthPayload {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String role;
  final Map<String, dynamic> userData;

  const _AuthPayload({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.role,
    required this.userData,
  });
}
