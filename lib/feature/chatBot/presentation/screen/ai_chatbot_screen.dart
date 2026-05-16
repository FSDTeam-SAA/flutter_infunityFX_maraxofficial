import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/implement/ai_chat_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/interface/ai_chat_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/model/ai_chat_model.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  AiChatInterface? _chatInterface;
  List<AiChat> _history = [];
  List<AiChatMessage> _messages = [];

  bool _isInitialLoading = true;
  bool _isSending = false;
  bool _isHistoryLoading = false;
  String? _currentChatId;
  String? _activeTitle;
  String? _loadError;
  String? _sendError;
  String? _lastFailedMessage;

  static const List<String> _quickSuggestions = [
    'Analyze EURUSD trend on H1',
    'Explain NFP risk',
    'Gold support and resistance',
    'Risk plan for a small account',
  ];

  @override
  void initState() {
    super.initState();
    _chatInterface = _resolveAiChatInterface();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialChat());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _messageFocusNode.unfocus,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF06111F), Color(0xFF092C42)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _buildHeader(),
                ),
                Expanded(child: _buildConversation()),
                _buildComposer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AiChatInterface? _resolveAiChatInterface() {
    if (Get.isRegistered<AiChatInterface>()) {
      return Get.find<AiChatInterface>();
    }
    if (!Get.isRegistered<AppPigeon>()) {
      return null;
    }
    return Get.put<AiChatInterface>(
      AiChatInterfaceImpl(appPigeon: Get.find<AppPigeon>()),
    );
  }

  Future<void> _loadInitialChat() async {
    final chatInterface = _chatInterface;
    if (chatInterface == null) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _loadError = 'AI chat service is unavailable. Please restart the app.';
      });
      return;
    }

    setState(() {
      _isInitialLoading = true;
      _loadError = null;
      _sendError = null;
    });

    final historyResult = await chatInterface.listAiChats();
    if (!mounted) return;

    await historyResult.fold<Future<void>>(
      (failure) async {
        if (!mounted) return;
        setState(() {
          _history = [];
          _messages = [];
          _currentChatId = null;
          _activeTitle = null;
          _isInitialLoading = false;
          _loadError = failure.uiMessage;
        });
      },
      (success) async {
        final chats = success.data ?? [];
        if (!mounted) return;
        setState(() => _history = chats);

        final latestChat = chats
            .where((chat) => chat.id.isNotEmpty)
            .firstOrNull;
        if (latestChat == null) {
          setState(() {
            _messages = [];
            _currentChatId = null;
            _activeTitle = null;
            _isInitialLoading = false;
          });
          return;
        }

        await _loadChat(latestChat.id, showBlockingLoader: false);
      },
    );
  }

  Future<void> _loadChat(
    String chatId, {
    bool showBlockingLoader = true,
    bool surfaceError = true,
  }) async {
    if (chatId.trim().isEmpty) return;
    final chatInterface = _chatInterface;
    if (chatInterface == null) return;

    if (showBlockingLoader && mounted) {
      setState(() {
        _isInitialLoading = true;
        _loadError = null;
        _sendError = null;
      });
    }

    final result = await chatInterface.getAiChat(chatId: chatId);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isInitialLoading = false;
          if (surfaceError) {
            _loadError = failure.uiMessage;
          }
        });
      },
      (success) {
        final chat = success.data;
        if (chat == null) {
          setState(() {
            _isInitialLoading = false;
            if (surfaceError) {
              _loadError = 'Unable to load this AI chat.';
            }
          });
          return;
        }

        setState(() {
          _currentChatId = chat.id.isNotEmpty ? chat.id : chatId;
          _activeTitle = chat.title;
          _messages = chat.visibleMessages;
          _isInitialLoading = false;
          _loadError = null;
          _sendError = null;
          _lastFailedMessage = null;
        });
        _scrollToBottom();
      },
    );
  }

  Future<void> _refreshHistory() async {
    final chatInterface = _chatInterface;
    if (chatInterface == null || _isHistoryLoading) return;

    setState(() => _isHistoryLoading = true);
    final result = await chatInterface.listAiChats();
    if (!mounted) return;

    result.fold(
      (_) => setState(() => _isHistoryLoading = false),
      (success) => setState(() {
        _history = success.data ?? [];
        _isHistoryLoading = false;
      }),
    );
  }

  Future<void> _handleSend(String value, {bool addUserBubble = true}) async {
    final message = value.trim();
    if (message.isEmpty || _isSending || _isInitialLoading) return;

    final chatInterface = _chatInterface;
    if (chatInterface == null) {
      setState(() {
        _sendError = 'AI chat service is unavailable. Please restart the app.';
        _lastFailedMessage = message;
      });
      return;
    }

    _messageController.clear();
    _messageFocusNode.unfocus();
    setState(() {
      if (addUserBubble) {
        _messages = [..._messages, AiChatMessage.localUser(message)];
      }
      _isSending = true;
      _sendError = null;
      _loadError = null;
      _lastFailedMessage = null;
    });
    _scrollToBottom();

    final result = await chatInterface.sendAiMessage(
      message: message,
      chatId: _currentChatId,
    );
    if (!mounted) return;

    await result.fold<Future<void>>(
      (failure) async {
        if (!mounted) return;
        setState(() {
          _isSending = false;
          _sendError = failure.uiMessage;
          _lastFailedMessage = message;
        });
        _scrollToBottom();
      },
      (success) async {
        final data = success.data;
        final responseChatId = data?.chatId.trim() ?? '';
        final reply = data?.reply.trim() ?? '';
        final resolvedChatId = responseChatId.isNotEmpty
            ? responseChatId
            : _currentChatId;

        if (!mounted) return;
        setState(() {
          _isSending = false;
          _currentChatId = resolvedChatId;
          if (reply.isNotEmpty) {
            _messages = [..._messages, AiChatMessage.localAssistant(reply)];
          } else {
            _sendError = 'The assistant returned an empty response.';
            _lastFailedMessage = message;
          }
        });
        _scrollToBottom();

        if (resolvedChatId != null && resolvedChatId.isNotEmpty) {
          await _loadChat(
            resolvedChatId,
            showBlockingLoader: false,
            surfaceError: false,
          );
        }
        unawaited(_refreshHistory());
      },
    );
  }

  void _retryLastMessage() {
    final message = _lastFailedMessage;
    if (message == null || message.trim().isEmpty) return;
    _handleSend(message, addUserBubble: false);
  }

  void _startNewChat() {
    if (_isSending) return;
    _messageFocusNode.unfocus();
    setState(() {
      _currentChatId = null;
      _activeTitle = null;
      _messages = [];
      _loadError = null;
      _sendError = null;
      _lastFailedMessage = null;
    });
  }

  Future<void> _openHistory() async {
    _messageFocusNode.unfocus();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _HistorySheet(
          chats: _history,
          selectedChatId: _currentChatId,
          isLoading: _isHistoryLoading,
          onSelect: (chat) {
            Navigator.of(context).pop();
            _loadChat(chat.id);
          },
        );
      },
    );
  }

  Widget _buildHeader() {
    final title = (_activeTitle?.trim().isNotEmpty ?? false)
        ? _activeTitle!.trim()
        : 'AI Assistant';
    final subtitle = _currentChatId == null
        ? 'New conversation'
        : '${_messages.length} messages';

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF31D6C8).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF31D6C8)),
          ),
          child: const Icon(Icons.smart_toy_outlined, color: Color(0xFF31D6C8)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF31D6C8),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          tooltip: 'Chat history',
          icon: Icons.history_rounded,
          onTap: _openHistory,
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          tooltip: 'New chat',
          icon: Icons.add_comment_outlined,
          onTap: _startNewChat,
        ),
      ],
    );
  }

  Widget _buildConversation() {
    if (_isInitialLoading && _messages.isEmpty) {
      return const _CenteredLoader();
    }

    if (_loadError != null && _messages.isEmpty) {
      return _StatePanel(
        icon: Icons.warning_amber_rounded,
        title: 'Could not load AI chat',
        message: _loadError!,
        actionLabel: 'Retry',
        onAction: _loadInitialChat,
      );
    }

    if (_messages.isEmpty) {
      return _buildEmptyState();
    }

    final itemCount =
        _messages.length + (_isSending ? 1 : 0) + (_sendError != null ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index < _messages.length) {
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? 2 : 14),
            child: _ChatBubble(message: _messages[index]),
          );
        }

        final typingIndex = _messages.length;
        if (_isSending && index == typingIndex) {
          return const Padding(
            padding: EdgeInsets.only(top: 14),
            child: _TypingBubble(),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: _InlineError(
            message: _sendError ?? 'Something went wrong.',
            onRetry: _retryLastMessage,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF31D6C8).withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Color(0xFF31D6C8),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'No messages yet',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start with a market, pair, or risk question.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: _quickSuggestions
                        .map(
                          (suggestion) => _SuggestionChip(
                            text: suggestion,
                            enabled: !_isSending && !_isInitialLoading,
                            onTap: () => _handleSend(suggestion),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF06111F).withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 52, maxHeight: 132),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                enabled: !_isSending && !_isInitialLoading,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
                cursorColor: const Color(0xFF31D6C8),
                decoration: InputDecoration(
                  hintText: _isSending
                      ? 'Waiting for AI response...'
                      : 'Ask about trading, risk, or markets',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: _handleSend,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _messageController,
            builder: (context, value, _) {
              final canSend =
                  value.text.trim().isNotEmpty &&
                  !_isSending &&
                  !_isInitialLoading;
              return _SendButton(
                enabled: canSend,
                isSending: _isSending,
                onTap: () => _handleSend(_messageController.text),
              );
            },
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }
}

class _ChatBubble extends StatelessWidget {
  final AiChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final size = MediaQuery.sizeOf(context);
    final maxBubbleWidth = math.min(size.width * 0.78, 560.0);
    final createdAt = message.createdAt?.toLocal();
    final timeLabel = createdAt == null
        ? ''
        : TimeOfDay.fromDateTime(createdAt).format(context);

    return Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isUser) ...[const _AssistantAvatar(), const SizedBox(width: 8)],
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                        colors: [Color(0xFF316BE6), Color(0xFF6D55D9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isUser ? null : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 6),
                  bottomRight: Radius.circular(isUser ? 6 : 18),
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      message.content,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.45,
                        fontWeight: isUser ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    if (timeLabel.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        timeLabel,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.54),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [_AssistantAvatar(), SizedBox(width: 8), _TypingIndicator()],
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final wave = math.sin(
                  (_controller.value * math.pi * 2) + index,
                );
                final opacity = 0.35 + ((wave + 1) / 2) * 0.65;
                return Container(
                  width: 7,
                  height: 7,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF31D6C8).withValues(alpha: opacity),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _AssistantAvatar extends StatelessWidget {
  const _AssistantAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: const Color(0xFF31D6C8).withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF31D6C8).withValues(alpha: 0.75),
        ),
      ),
      child: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF31D6C8)),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final bool enabled;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.text,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF31D6C8).withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final bool enabled;
  final bool isSending;
  final VoidCallback onTap;

  const _SendButton({
    required this.enabled,
    required this.isSending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Send',
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.48,
          duration: const Duration(milliseconds: 180),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF31D6C8), Color(0xFF316BE6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF31D6C8).withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: isSending
                ? const Padding(
                    padding: EdgeInsets.all(15),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B6B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFF6B6B).withValues(alpha: 0.36),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFFFC9C9),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                color: const Color(0xFF31D6C8),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatePanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _StatePanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFFD166), size: 46),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenteredLoader extends StatelessWidget {
  const _CenteredLoader();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: Color(0xFF31D6C8)),
    );
  }
}

class _HistorySheet extends StatelessWidget {
  final List<AiChat> chats;
  final String? selectedChatId;
  final bool isLoading;
  final ValueChanged<AiChat> onSelect;

  const _HistorySheet({
    required this.chats,
    required this.selectedChatId,
    required this.isLoading,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomPadding),
      decoration: const BoxDecoration(
        color: Color(0xFF071624),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                'AI chat history',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (chats.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No saved AI chats yet',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: chats.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final selected = chat.id == selectedChatId;
                  return InkWell(
                    onTap: chat.id.isEmpty ? null : () => onSelect(chat),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF31D6C8).withValues(alpha: 0.12)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF31D6C8).withValues(alpha: 0.65)
                              : Colors.white.withValues(alpha: 0.09),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            color: selected
                                ? const Color(0xFF31D6C8)
                                : Colors.white.withValues(alpha: 0.72),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  chat.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatHistoryDate(
                                    context,
                                    chat.lastMessageAt ?? chat.updatedAt,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white.withValues(alpha: 0.58),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white54,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  String _formatHistoryDate(BuildContext context, DateTime? value) {
    if (value == null) {
      return 'No date';
    }
    final local = value.toLocal();
    final now = DateTime.now();
    final isToday =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (isToday) {
      return TimeOfDay.fromDateTime(local).format(context);
    }
    return '${local.day}/${local.month}/${local.year}';
  }
}
