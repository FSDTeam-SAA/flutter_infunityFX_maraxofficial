import 'package:dartz/dartz.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/interface/profile_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/mt_account_model.dart';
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

  @override
  Future<Either<DataCRUDFailure, Success<List<MtAccount>>>>
  fetchMtAccounts() async {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.get(ApiEndpoints.mtList);
        final responseBody = response.data is Map
            ? Map<String, dynamic>.from(response.data)
            : <String, dynamic>{};
        final dynamic data = responseBody['data'];
        final accounts = <MtAccount>[];

        void addFromList(List<dynamic> items) {
          for (final item in items) {
            if (item is Map<String, dynamic>) {
              accounts.add(MtAccount.fromJson(item));
            } else if (item is Map) {
              accounts.add(MtAccount.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }

        if (data is List) {
          addFromList(data);
        } else if (data is Map) {
          final nested = data['accounts'] ?? data['list'] ?? data['data'];
          if (nested is List) {
            addFromList(nested);
          } else if (data.isNotEmpty) {
            accounts.add(MtAccount.fromJson(Map<String, dynamic>.from(data)));
          }
        }

        return Success<List<MtAccount>>(
          message: responseBody['message']?.toString() ?? 'Accounts fetched',
          data: accounts,
        );
      },
    );
  }

  @override
  Future<Either<DataCRUDFailure, Success<String>>> connectMtAccount({
    required MtConnectRequest param,
  }) async {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.post(
          ApiEndpoints.mtConnect,
          data: param.toJson(),
        );
        final responseBody = response.data is Map
            ? Map<String, dynamic>.from(response.data)
            : <String, dynamic>{};
        return Success<String>(
          message: responseBody['message']?.toString() ?? 'Account connected',
          data: responseBody['message']?.toString() ?? 'Account connected',
        );
      },
    );
  }

  @override
  Future<Either<DataCRUDFailure, Success<MtAccountSummary>>>
  fetchMtAccountSummary({required String accountId}) async {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.get(ApiEndpoints.mtSummary(accountId));
        final responseBody = response.data is Map
            ? Map<String, dynamic>.from(response.data)
            : <String, dynamic>{};

        return Success<MtAccountSummary>(
          message:
              responseBody['message']?.toString() ?? 'Account summary fetched',
          data: MtAccountSummary.fromJson(responseBody),
        );
      },
    );
  }
}
