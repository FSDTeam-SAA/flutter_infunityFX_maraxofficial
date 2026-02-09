import 'package:dartz/dartz.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/base_repository.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/profile_response_model.dart';

abstract base class ProfileInterface extends BaseRepository {
  Future<Either<DataCRUDFailure, Success<ProfileData>>> fetchProfile();
}
