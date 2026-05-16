import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/failure.dart';
import 'package:ifinityfx_maraxofficiel/core/api_handler/success.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/interface/ai_chat_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/model/ai_chat_model.dart';

final class AiChatInterfaceImpl extends AiChatInterface {
  final AppPigeon appPigeon;

  AiChatInterfaceImpl({required this.appPigeon});

  @override
  Future<Either<DataCRUDFailure, Success<List<AiChat>>>> listAiChats() {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.get(ApiEndpoints.listAiChats);
        final chats = AiChat.listFromPayload(response.data);
        return Success<List<AiChat>>(
          message: _readResponseMessage(response.data, 'Chats loaded'),
          data: chats,
        );
      },
    );
  }

  @override
  Future<Either<DataCRUDFailure, Success<AiChat>>> getAiChat({
    required String chatId,
  }) {
    return asyncTryCatch(
      tryFunc: () async {
        final response = await appPigeon.get(ApiEndpoints.getAiChat(chatId));
        final responseBody = _asMap(response.data);
        final payload = _asMap(responseBody['data']).isEmpty
            ? responseBody
            : _asMap(responseBody['data']);
        return Success<AiChat>(
          message: _readResponseMessage(response.data, 'Chat loaded'),
          data: AiChat.fromJson(payload),
        );
      },
    );
  }

  @override
  Future<Either<DataCRUDFailure, Success<SendAiMessageResult>>> sendAiMessage({
    required String message,
    String? chatId,
    String? imagePath,
  }) {
    return asyncTryCatch(
      tryFunc: () async {
        final hasImage = imagePath != null && imagePath.trim().isNotEmpty;
        final requestData = hasImage
            ? FormData.fromMap(<String, dynamic>{
                'message': message,
                if (chatId != null && chatId.trim().isNotEmpty)
                  'chatId': chatId.trim(),
                'image': await MultipartFile.fromFile(
                  imagePath.trim(),
                  filename: imagePath.trim().split('/').last,
                ),
              })
            : <String, dynamic>{
                'message': message,
                if (chatId != null && chatId.trim().isNotEmpty)
                  'chatId': chatId.trim(),
              };

        final response = await appPigeon.post(
          ApiEndpoints.sendAiMessage,
          data: requestData,
        );
        return Success<SendAiMessageResult>(
          message: _readResponseMessage(response.data, 'Message sent'),
          data: SendAiMessageResult.fromJson(response.data),
        );
      },
    );
  }

  String _readResponseMessage(dynamic value, String fallback) {
    final map = _asMap(value);
    final message = map['message']?.toString().trim() ?? '';
    return message.isEmpty ? fallback : message;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }
}
