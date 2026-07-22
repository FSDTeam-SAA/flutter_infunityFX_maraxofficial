import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/implement/ai_chat_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/interface/ai_chat_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/model/ai_chat_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();

  AiChatInterface? _chatInterface;
  List<AiChat> _history = [];
  List<AiChatMessage> _messages = [];

  bool _isInitialLoading = true;
  bool _isSending = false;
  bool _isHistoryLoading = false;
  String? _currentChatId;
  String? _loadError;
  String? _sendError;
  String? _lastFailedMessage;
  String? _lastFailedImagePath;
  XFile? _pickedImage;

  static const List<String> _quickSuggestions = [
    'Gold analysis today',
    'What is NFP?',
    'What leverage with €500?',
    'Best timeframe for scalping',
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
    final horizontalPadding = _screenHorizontalPadding(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _messageFocusNode.unfocus,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0c2c56), Color(0xFF081735)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    8,
                  ),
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
        _loadError =
            'AI chat service is unavailable. Please restart the app.'.tr;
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
              _loadError = 'Unable to load this AI chat.'.tr;
            }
          });
          return;
        }

        setState(() {
          _currentChatId = chat.id.isNotEmpty ? chat.id : chatId;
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

  Future<void> _handleSend(
    String value, {
    bool addUserBubble = true,
    String? imagePathOverride,
  }) async {
    final typedMessage = value.trim();
    final imagePath = imagePathOverride ?? _pickedImage?.path;
    final hasImage = imagePath != null && imagePath.trim().isNotEmpty;
    if ((typedMessage.isEmpty && !hasImage) ||
        _isSending ||
        _isInitialLoading) {
      return;
    }

    final message = typedMessage.isEmpty
        ? 'Please analyze this image.'.tr
        : typedMessage;
    final displayMessage = hasImage
        ? typedMessage.isEmpty
              ? '[Image attached]'.tr
              : '$typedMessage\n${'[Image attached]'.tr}'
        : typedMessage;

    final chatInterface = _chatInterface;
    if (chatInterface == null) {
      setState(() {
        _sendError =
            'AI chat service is unavailable. Please restart the app.'.tr;
        _lastFailedMessage = message;
        _lastFailedImagePath = imagePath;
      });
      return;
    }

    _messageController.clear();
    _messageFocusNode.unfocus();
    setState(() {
      _pickedImage = null;
      if (addUserBubble) {
        _messages = [..._messages, AiChatMessage.localUser(displayMessage)];
      }
      _isSending = true;
      _sendError = null;
      _loadError = null;
      _lastFailedMessage = null;
      _lastFailedImagePath = null;
    });
    _scrollToBottom();

    final result = await chatInterface.sendAiMessage(
      message: message,
      chatId: _currentChatId,
      imagePath: imagePath,
    );
    if (!mounted) return;

    await result.fold<Future<void>>(
      (failure) async {
        if (!mounted) return;
        setState(() {
          _isSending = false;
          _sendError = failure.uiMessage;
          _lastFailedMessage = message;
          _lastFailedImagePath = imagePath;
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
            _lastFailedImagePath = imagePath;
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
    final imagePath = _lastFailedImagePath;
    if ((message == null || message.trim().isEmpty) &&
        (imagePath == null || imagePath.trim().isEmpty)) {
      return;
    }
    _handleSend(
      message ?? '',
      addUserBubble: false,
      imagePathOverride: imagePath,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isSending || _isInitialLoading) return;
    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1600,
    );
    if (image == null || !mounted) return;
    setState(() => _pickedImage = image);
  }

  Future<void> _openImagePicker() async {
    if (_isSending || _isInitialLoading) return;
    _messageFocusNode.unfocus();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF071624),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF7fb3ff),
                  ),
                  title: Text(
                    'Take Photo'.tr,
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.image_outlined,
                    color: Color(0xFF7fb3ff),
                  ),
                  title: Text(
                    'Choose from Gallery'.tr,
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openHistory() async {
    _messageFocusNode.unfocus();
    await _refreshHistory();
    if (!mounted) return;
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
    return Row(
      children: [
        const _BotMark(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'IfinityFX',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              shadows: [
                Shadow(
                  color: const Color(0xFF7EF7F3).withValues(alpha: 0.62),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ),
        _HeaderIconButton(
          icon: Icons.history_rounded,
          tooltip: 'Chat history'.tr,
          onTap: _openHistory,
        ),
        const SizedBox(width: 10),
        const _ProBadge(),
      ],
    );
  }

  Widget _buildConversation() {
    final horizontalPadding = _screenHorizontalPadding(context);
    final listBottomPadding = _chatBottomClearance(context);

    if (_isInitialLoading && _messages.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          listBottomPadding,
        ),
        children: const [
          _WelcomeCard(),
          SizedBox(height: 18),
          _CenteredLoader(),
        ],
      );
    }

    if (_loadError != null && _messages.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          listBottomPadding,
        ),
        children: [
          const _WelcomeCard(),
          const SizedBox(height: 18),
          _StatePanel(
            icon: Icons.warning_amber_rounded,
            title: 'Could not load AI chat'.tr,
            message: _loadError!,
            actionLabel: 'Retry'.tr,
            onAction: _loadInitialChat,
          ),
        ],
      );
    }

    final children = <Widget>[
      const _WelcomeCard(),
      const SizedBox(height: 18),
      const _AssistantIdentity(),
      const SizedBox(height: 14),
      _SuggestionPanel(
        suggestions: _quickSuggestions,
        enabled: !_isSending && !_isInitialLoading,
        onSuggestionTap: _handleSend,
      ),
      if (_messages.isEmpty) const SizedBox(height: 22),
      for (final message in _messages) ...[
        const SizedBox(height: 18),
        _ChatBubble(message: message),
      ],
      if (_isSending) ...[const SizedBox(height: 18), const _TypingBubble()],
      if (_sendError != null) ...[
        const SizedBox(height: 24),
        _InlineError(
          message: _sendError ?? 'Something went wrong.'.tr,
          onRetry: _retryLastMessage,
        ),
      ],
    ];

    return ListView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        12,
        horizontalPadding,
        listBottomPadding,
      ),
      children: children,
    );
  }

  Widget _buildComposer() {
    final horizontalPadding = _screenHorizontalPadding(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final composerBottomPadding = keyboardInset > 0
        ? 12.0
        : MediaQuery.paddingOf(context).bottom + 54.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        8,
        horizontalPadding,
        composerBottomPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pickedImage != null) ...[
            _ImageAttachmentPreview(
              image: _pickedImage!,
              onRemove: () => setState(() => _pickedImage = null),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _ComposerIconButton(
                icon: Icons.camera_alt_outlined,
                tooltip: 'Upload image'.tr,
                enabled: !_isSending && !_isInitialLoading,
                onTap: _openImagePicker,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 50,
                  decoration: _chatPanelDecoration(radius: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _messageController,
                    focusNode: _messageFocusNode,
                    enabled: !_isSending && !_isInitialLoading,
                    minLines: 1,
                    maxLines: 1,
                    textInputAction: TextInputAction.send,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    cursorColor: const Color(0xFF11B7FF),
                    decoration: InputDecoration(
                      hintText:
                          (_isSending
                                  ? 'Waiting for AI response...'
                                  : _pickedImage == null
                                  ? 'Ask me anything about trading...'
                                  : 'Add a message for this image...')
                              .tr,
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.58),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      filled: false,
                    ),
                    onSubmitted: _handleSend,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _messageController,
                builder: (context, value, _) {
                  final canSend =
                      (value.text.trim().isNotEmpty || _pickedImage != null) &&
                      !_isSending &&
                      !_isInitialLoading;
                  return _ComposerIconButton(
                    icon: Icons.send_rounded,
                    tooltip: 'Send'.tr,
                    enabled: canSend,
                    isBusy: _isSending,
                    onTap: () => _handleSend(_messageController.text),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  double _chatBottomClearance(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboardInset > 0) return 24;
    return MediaQuery.paddingOf(context).bottom + 108;
  }
}

BoxDecoration _chatPanelDecoration({double radius = 10}) {
  return BoxDecoration(
    gradient: LinearGradient(
      colors: [
        const Color(0xFF10345d).withValues(alpha: 0.96),
        const Color(0xFF0c1f40).withValues(alpha: 0.98),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: const Color(0xFF4a7ec5), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.18),
        blurRadius: 14,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: _chatPanelDecoration(radius: 14),
      child: Text(
        '👋 Hello! I am your AI trading assistant.\nHow can I help you today?'
            .tr,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 15.5,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AssistantIdentity extends StatelessWidget {
  const _AssistantIdentity();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _BotMark(size: 44),
        const SizedBox(width: 10),
        Text(
          'InfinityFX',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            shadows: [
              Shadow(
                color: const Color(0xFF8DFEF5).withValues(alpha: 0.72),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF0f315b).withValues(alpha: 0.92),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF4a7ec5).withValues(alpha: 0.7),
            ),
          ),
          child: Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.92),
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'PRO',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF13BAFF).withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.pinkAccent.shade100, size: 18),
            const SizedBox(width: 6),
            Text(
              'PRO',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionPanel extends StatelessWidget {
  final List<String> suggestions;
  final bool enabled;
  final ValueChanged<String> onSuggestionTap;

  const _SuggestionPanel({
    required this.suggestions,
    required this.enabled,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10345d).withValues(alpha: 0.96),
            const Color(0xFF0c1f40).withValues(alpha: 0.98),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF4a7ec5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick suggestions:'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final suggestion in suggestions)
                _SuggestionChip(
                  text: suggestion.tr,
                  enabled: enabled,
                  onTap: () => onSuggestionTap(suggestion.tr),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final AiChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final size = MediaQuery.sizeOf(context);

    if (isUser) {
      final maxBubbleWidth = math.min(size.width * 0.68, 340.0);
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1c73c9).withValues(alpha: 0.95),
                  const Color(0xFF0f3d76).withValues(alpha: 0.95),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Text(
              message.content,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AssistantIdentity(),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: _chatPanelDecoration(radius: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick suggestions:'.tr,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SelectableText(
                message.content,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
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
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AssistantIdentity(),
        SizedBox(height: 14),
        _TypingIndicator(),
      ],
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

class _BotMark extends StatelessWidget {
  final double size;

  const _BotMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Icon(
        Icons.smart_toy_outlined,
        color: const Color(0xFF00B7FF),
        size: size * 0.9,
        shadows: [
          Shadow(
            color: const Color(0xFF00D7FF).withValues(alpha: 0.35),
            blurRadius: 10,
          ),
        ],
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
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1b4a97).withValues(alpha: 0.95),
                const Color(0xFF113167).withValues(alpha: 0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.left,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ComposerIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool isBusy;
  final VoidCallback onTap;

  const _ComposerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.enabled = true,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.48,
          duration: const Duration(milliseconds: 180),
          child: Container(
            width: 50,
            height: 50,
            decoration: _chatPanelDecoration(radius: 12),
            child: isBusy
                ? const Padding(
                    padding: EdgeInsets.all(15),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF00B7FF),
                    ),
                  )
                : Icon(icon, color: const Color(0xFF7fb3ff), size: 24),
          ),
        ),
      ),
    );
  }
}

class _ImageAttachmentPreview extends StatelessWidget {
  final XFile image;
  final VoidCallback onRemove;

  const _ImageAttachmentPreview({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final fileName = image.name.trim().isEmpty
        ? 'Selected image'.tr
        : image.name;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0c1f40).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4a7ec5), width: 1),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(image.path),
              width: 42,
              height: 42,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 42,
                height: 42,
                color: Colors.white.withValues(alpha: 0.08),
                child: const Icon(
                  Icons.image_outlined,
                  color: Color(0xFF7fb3ff),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Remove image'.tr,
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: Colors.white70, size: 20),
          ),
        ],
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
              'Retry'.tr,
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
                'AI chat history'.tr,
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
                  'No saved AI chats yet'.tr,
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
      return 'No date'.tr;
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
    return DateFormat.yMd(Get.locale?.languageCode).format(local);
  }
}

double _screenHorizontalPadding(BuildContext context) {
  return _clampDouble(MediaQuery.sizeOf(context).width * 0.05, 16, 22);
}

double _clampDouble(double value, double min, double max) {
  return value.clamp(min, max).toDouble();
}
