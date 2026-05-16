import 'package:dartz/dartz.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/base_repository.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/model/ai_chat_model.dart';

abstract base class AiChatInterface extends BaseRepository {
  Future<Either<DataCRUDFailure, Success<List<AiChat>>>> listAiChats();

  Future<Either<DataCRUDFailure, Success<AiChat>>> getAiChat({
    required String chatId,
  });

  Future<Either<DataCRUDFailure, Success<SendAiMessageResult>>> sendAiMessage({
    required String message,
    String? chatId,
    String? imagePath,
  });
}
