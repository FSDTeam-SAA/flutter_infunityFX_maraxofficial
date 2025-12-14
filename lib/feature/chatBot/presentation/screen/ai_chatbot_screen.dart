import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatItem> _items = [];

  final List<String> _quickSuggestions = const [
    'Gold analysis today',
    'What is NFP?',
    'What leverage with €500?',
    'Best timeframe for scalping',
  ];

  final Map<String, _BotReply> _botReplies = {
    'gold analysis today': _BotReply(
      text:
          'Gold is showing steady momentum today. Bulls are defending the 50-day EMA and watching  as the next resistance. Support sits near ; a drop below could invite deeper pullbacks. I can break down shorter-term levels if you want.',
    ),
    'what is nfp': const _BotReply(
      text:
          'NFP stands for Non-Farm Payrolls. It measures the number of jobs added (or lost) in the US, excluding farm workers. It usually creates strong USD and gold moves on release, so traders often reduce risk or wait for the first 5–15 minutes of volatility to settle.',
    ),
    'what leverage with €500?': const _BotReply(
      text: _leverageCopy,
      isInfoPanel: true,
    ),
    'best timeframe for scalping': const _BotReply(
      text:
          'For scalping, most traders stick to the 1–5 minute charts with a higher-timeframe bias from the 15m/1h. Tight spreads and fast execution matter more than leverage here—keep risk per trade small (often 0.25–0.5%).',
    ),
  };

  @override
  void initState() {
    super.initState();
    _seedConversation();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF050b18), Color(0xFF0a1f3d)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: _buildHeader(),
              ),
              Expanded(
                child: Stack(
                  children: [
                    ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 120),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, index) => _buildChatItem(_items[index]),
                    ),
                    Positioned(right: 22, bottom: 96, child: _reactionButton()),
                  ],
                ),
              ),
              _buildComposer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(children: [_brandChip(), const Spacer(), _proBadge()]);
  }

  Widget _buildChatItem(_ChatItem item) {
    switch (item.type) {
      case _ChatItemType.bubble:
        return _chatBubble(item);
      case _ChatItemType.suggestionPanel:
        return _suggestionPanel(item.suggestions ?? _quickSuggestions);
      case _ChatItemType.infoPanel:
        return _infoPanel(item.title ?? 'Quick suggestions:', item.text ?? '');
    }
  }

  Widget _chatBubble(_ChatItem item) {
    final bool isUser = item.isUser;
    final Alignment alignment = isUser
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final CrossAxisAlignment crossAxisAlignment = isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    final Gradient bubbleGradient = isUser
        ? const LinearGradient(
            colors: [Color(0xFF5b4fd3), Color(0xFF1a4e9a)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF12478c), Color(0xFF0d2e63)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final BorderRadius radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isUser ? 18 : 6),
      bottomRight: Radius.circular(isUser ? 6 : 18),
    );

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (!isUser) ...[_brandChip(), const SizedBox(height: 6)],
        Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: bubbleGradient,
                borderRadius: radius,
                border: Border.all(color: Colors.white.withOpacity(0.12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Text(
                  item.text ?? '',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: item.emphasize ? 18 : 16,
                    fontWeight: item.emphasize
                        ? FontWeight.w700
                        : FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _suggestionPanel(List<String> suggestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _brandChip(),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF123e78), Color(0xFF0c2b58)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 16,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick suggestions:',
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
                children: suggestions
                    .map(
                      (s) => _suggestionButton(s, onTap: () => _handleSend(s)),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoPanel(String title, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _brandChip(),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF123e78), Color(0xFF0c2b58)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                text,
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.92),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComposer() {
    const double buttonSize = 52;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
      child: Row(
        children: [
          _circleButton(
            icon: Icons.camera_alt_outlined,
            size: buttonSize,
            onTap: () {},
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: buttonSize,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1b4a97), Color(0xFF113167)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: TextField(
                controller: _messageController,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'Ask me anything about trading...',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                onSubmitted: _handleSend,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _circleButton(
            icon: Icons.send_rounded,
            size: buttonSize,
            onTap: () => _handleSend(_messageController.text),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required double size,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2b65c8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.22),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
          ],
          gradient: const LinearGradient(
            colors: [Color(0xFF1b4a97), Color(0xFF0e2555)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _suggestionButton(String text, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF235ab6), Color(0xFFa186d7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _reactionButton() {
    return GestureDetector(
      onTap: () => _handleSend('WOW 😍'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF5b4fd3), Color(0xFF1a4e9a)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.24),
              blurRadius: 16,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'WOW',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            const Text('😍', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _brandChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF17d7e0).withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF17d7e0)),
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              size: 18,
              color: Color(0xFF17d7e0),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'InfinityFX',
            style: GoogleFonts.poppins(
              color: const Color(0xFF76f8ff),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _proBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1ac0ff), Color(0xFF0586d8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 10),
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
    );
  }

  void _seedConversation() {
    _items.addAll([
      const _ChatItem.bubble(
        text:
            '👋 Hello! I am your AI trading assistant.\nHow can I help you today?',
        isUser: false,
        emphasize: true,
      ),
      const _ChatItem.bubble(text: 'Hey! 👋', isUser: true),
      _ChatItem.suggestionPanel(suggestions: _quickSuggestions),
    ]);
    _enqueueResponse(
      'What leverage with €500?',
      addUserBubble: true,
      initialDelay: Duration.zero,
    );
  }

  void _handleSend(String value) {
    final String message = value.trim();
    if (message.isEmpty) return;
    _messageController.clear();
    FocusScope.of(context).unfocus();
    _enqueueResponse(message, addUserBubble: true);
  }

  void _enqueueResponse(
    String message, {
    bool addUserBubble = false,
    Duration initialDelay = const Duration(milliseconds: 220),
  }) {
    if (addUserBubble) {
      setState(() {
        _items.add(_ChatItem.bubble(text: message, isUser: true));
      });
    }

    final _BotReply reply = _resolveReply(message);
    _scrollToBottom();

    Future<void>.delayed(initialDelay, () {
      if (!mounted) return;
      setState(() {
        if (reply.isInfoPanel) {
          _items.add(
            _ChatItem.infoPanel(title: 'Quick suggestions:', text: reply.text),
          );
        } else {
          _items.add(_ChatItem.bubble(text: reply.text, isUser: false));
        }
      });
      _scrollToBottom();
    });
  }

  _BotReply _resolveReply(String message) {
    final String key = message.toLowerCase();
    for (final entry in _botReplies.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    return const _BotReply(
      text:
          "I'm here and ready. Share the market, pair, or setup you're watching and I'll break it down with key levels, risk tips, and possible next steps.",
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }
}

class _BotReply {
  final String text;
  final bool isInfoPanel;
  const _BotReply({required this.text, this.isInfoPanel = false});
}

enum _ChatItemType { bubble, suggestionPanel, infoPanel }

class _ChatItem {
  final _ChatItemType type;
  final String? text;
  final String? title;
  final List<String>? suggestions;
  final bool isUser;
  final bool emphasize;

  const _ChatItem.bubble({
    required this.text,
    required this.isUser,
    this.emphasize = false,
  }) : type = _ChatItemType.bubble,
       title = null,
       suggestions = null;

  _ChatItem.suggestionPanel({required this.suggestions, this.title})
    : type = _ChatItemType.suggestionPanel,
      text = null,
      isUser = false,
      emphasize = false;

  _ChatItem.infoPanel({required this.title, required this.text})
    : type = _ChatItemType.infoPanel,
      suggestions = null,
      isUser = false,
      emphasize = false;
}

const String _leverageCopy =
    'With €500, leverage allows you to control a position size much larger than your initial deposit, but the leverage ratio you can use depends on your broker and regulatory restrictions. For example, 1:500 leverage means your €500 deposit can control a position worth €250,000 (500 x €500). While high leverage amplifies potential profits, it also drastically increases risk, so it\'s crucial to use risk management tools like stop-loss orders and to understand the potential for rapid losses.';
