class AiChat {
  final String id;
  final String title;
  final String provider;
  final String model;
  final String? systemPrompt;
  final List<AiChatMessage> messages;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final AiChatMeta meta;

  const AiChat({
    required this.id,
    required this.title,
    required this.provider,
    required this.model,
    required this.messages,
    required this.meta,
    this.systemPrompt,
    this.lastMessageAt,
    this.createdAt,
    this.updatedAt,
  });

  List<AiChatMessage> get visibleMessages =>
      messages.where((message) => !message.isSystem).toList();

  factory AiChat.fromJson(Map<String, dynamic> json) {
    final rawMessages = _asList(json['messages']);
    return AiChat(
      id: _readString(json['_id'] ?? json['id'] ?? json['chatId']),
      title: _readString(json['title'], fallback: 'AI Assistant'),
      provider: _readString(json['provider'], fallback: 'openai'),
      model: _readString(json['model'], fallback: 'gpt-4o-mini'),
      systemPrompt: _readOptionalString(json['systemPrompt']),
      messages: rawMessages
          .map(_asMap)
          .where((message) => message.isNotEmpty)
          .map(AiChatMessage.fromJson)
          .toList(),
      lastMessageAt: _readDate(json['lastMessageAt']),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
      meta: AiChatMeta.fromJson(_asMap(json['meta'])),
    );
  }

  static List<AiChat> listFromPayload(dynamic payload) {
    final normalized = _unwrapData(payload);
    final rawChats = normalized is List
        ? normalized
        : _asList(
            _asMap(normalized)['chats'] ??
                _asMap(normalized)['items'] ??
                _asMap(normalized)['results'],
          );

    return rawChats
        .map(_asMap)
        .where((chat) => chat.isNotEmpty)
        .map(AiChat.fromJson)
        .toList();
  }
}

class AiChatMessage {
  final String role;
  final String content;
  final int? tokens;
  final DateTime? createdAt;

  const AiChatMessage({
    required this.role,
    required this.content,
    this.tokens,
    this.createdAt,
  });

  bool get isUser => role.toLowerCase() == 'user';
  bool get isAssistant => role.toLowerCase() == 'assistant';
  bool get isSystem => role.toLowerCase() == 'system';

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    return AiChatMessage(
      role: _readString(json['role'], fallback: 'assistant'),
      content: _readString(json['content'] ?? json['text']),
      tokens: _readInt(json['tokens']),
      createdAt: _readDate(json['createdAt'] ?? json['timestamp']),
    );
  }

  factory AiChatMessage.localUser(String content) {
    return AiChatMessage(
      role: 'user',
      content: content,
      createdAt: DateTime.now(),
    );
  }

  factory AiChatMessage.localAssistant(String content) {
    return AiChatMessage(
      role: 'assistant',
      content: content,
      createdAt: DateTime.now(),
    );
  }
}

class AiChatMeta {
  final int totalTokens;
  final double costUSD;

  const AiChatMeta({required this.totalTokens, required this.costUSD});

  factory AiChatMeta.fromJson(Map<String, dynamic> json) {
    return AiChatMeta(
      totalTokens: _readInt(json['totalTokens']) ?? 0,
      costUSD: _readDouble(json['costUSD']) ?? 0,
    );
  }
}

class SendAiMessageResult {
  final String chatId;
  final String reply;
  final Map<String, dynamic> usage;

  const SendAiMessageResult({
    required this.chatId,
    required this.reply,
    required this.usage,
  });

  factory SendAiMessageResult.fromJson(dynamic payload) {
    final normalized = _unwrapData(payload);
    final json = _asMap(normalized);
    final nestedMessage = _asMap(json['message']);
    final nestedChoice = _firstChoiceMessage(json['choices']);

    return SendAiMessageResult(
      chatId: _readString(json['chatId'] ?? json['_id'] ?? json['id']),
      reply: _readString(
        json['reply'] ??
            json['content'] ??
            nestedMessage['content'] ??
            nestedChoice['content'],
      ),
      usage: _asMap(json['usage']),
    );
  }
}

dynamic _unwrapData(dynamic value) {
  final map = _asMap(value);
  if (map.containsKey('data')) {
    return map['data'];
  }
  return value;
}

Map<String, dynamic> _firstChoiceMessage(dynamic value) {
  final choices = _asList(value);
  if (choices.isEmpty) {
    return <String, dynamic>{};
  }
  return _asMap(_asMap(choices.first)['message']);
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

List<dynamic> _asList(dynamic value) {
  if (value is List) {
    return value;
  }
  return const <dynamic>[];
}

String _readString(dynamic value, {String fallback = ''}) {
  final stringValue = value?.toString().trim() ?? '';
  return stringValue.isEmpty ? fallback : stringValue;
}

String? _readOptionalString(dynamic value) {
  final stringValue = value?.toString().trim();
  return stringValue == null || stringValue.isEmpty ? null : stringValue;
}

int? _readInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '');
}

double? _readDouble(dynamic value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '');
}

DateTime? _readDate(dynamic value) {
  if (value is DateTime) {
    return value;
  }
  final stringValue = value?.toString();
  if (stringValue == null || stringValue.isEmpty) {
    return null;
  }
  return DateTime.tryParse(stringValue);
}
