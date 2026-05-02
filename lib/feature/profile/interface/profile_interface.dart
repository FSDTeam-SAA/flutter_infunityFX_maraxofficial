import 'package:dartz/dartz.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/base_repository.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/mt_account_model.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/profile_response_model.dart';

abstract base class ProfileInterface extends BaseRepository {
  Future<Either<DataCRUDFailure, Success<ProfileData>>> fetchProfile();

  Future<Either<DataCRUDFailure, Success<List<MtAccount>>>> fetchMtAccounts();

  Future<Either<DataCRUDFailure, Success<String>>> connectMtAccount({
    required MtConnectRequest param,
  });

  Future<Either<DataCRUDFailure, Success<MtAccountSummary>>>
  fetchMtAccountSummary({required String accountId});
}
