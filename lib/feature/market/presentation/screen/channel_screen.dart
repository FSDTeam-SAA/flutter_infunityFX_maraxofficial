import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:intl/intl.dart';

class ChannelScreen extends StatefulWidget {
  const ChannelScreen({super.key});

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  late Future<List<_MarketChannel>> _channelsFuture;
  bool _alertsEnabled = false;

  @override
  void initState() {
    super.initState();
    _channelsFuture = _loadChannels();
  }

  Future<List<_MarketChannel>> _loadChannels() async {
    final response = await Get.find<AppPigeon>().get(
      ApiEndpoints.marketChannels,
    );
    return _readDataList(response.data)
        .whereType<Map>()
        .map((item) => _MarketChannel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _refresh() async {
    final nextFuture = _loadChannels();
    setState(() {
      _channelsFuture = nextFuture;
    });
    try {
      await nextFuture;
    } catch (_) {
      // FutureBuilder owns the visible error state.
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clamp(size.width * 0.055, 18, 26);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0b2c58), Color(0xFF071b38)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<_MarketChannel>>(
            future: _channelsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF11B7FF)),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return _errorState();
              }

              final channels = snapshot.data!;
              return RefreshIndicator(
                color: const Color(0xFF11B7FF),
                backgroundColor: const Color(0xFF0f3d76),
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    140 + bottomInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      if (channels.isEmpty)
                        _emptyCard('No market channels available yet.'.tr)
                      else
                        ...List.generate(channels.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == channels.length - 1 ? 0 : 16,
                            ),
                            child: _channelCard(channels[index]),
                          );
                        }),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, color: Color(0xFF7FE6FF), size: 44),
            const SizedBox(height: 14),
            Text(
              'Market channels could not load'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check the backend connection and try again.'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _channelsFuture = _loadChannels();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1c73c9),
                foregroundColor: Colors.white,
              ),
              child: Text('Retry'.tr),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'Markets'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        _alertButton(),
      ],
    );
  }

  Widget _alertButton() {
    return GestureDetector(
      onTap: () {
        setState(() => _alertsEnabled = !_alertsEnabled);
        _showSnackBar(
          (_alertsEnabled ? 'Alerts enabled' : 'Alerts disabled').tr,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1bb2ff), Color(0xFF0a6fd1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Manage Alerts'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              _alertsEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_none,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _channelCard(_MarketChannel channel) {
    final bool isOpen = !channel.locked;
    final bool isRobotResult = channel.key.contains('robot');
    final bool isAnnouncement = channel.key.contains('announcement');

    return _sectionContainer(
      gradientColors: const [Color(0xFF0b2f5d), Color(0xFF081f3c)],
      borderColor: isOpen && isRobotResult
          ? const Color(0xFF2ac08a)
          : const Color(0xFF1c71c7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _channelHeader(
            channel,
            compact: channel.locked && channel.messages.isEmpty,
          ),
          if (channel.locked && channel.messages.isEmpty) ...[
            const SizedBox(height: 12),
            _lockedPanel(
              message: 'Unlock this channel to view messages'.tr,
              actionLabel: 'Upgrade to Premium'.tr,
            ),
          ] else ...[
            const SizedBox(height: 12),
            _divider(),
            const SizedBox(height: 12),
            if (channel.messages.isEmpty)
              _emptyCard('No messages in this channel yet.'.tr)
            else
              for (int i = 0; i < channel.messages.length; i++) ...[
                isAnnouncement
                    ? _messageTile(
                        label: i == 0
                            ? '@count days ago'.trParams({'count': '2'})
                            : '@count days ago'.trParams({'count': '5'}),
                        message: channel.messages[i],
                        icon: i == 0 ? Icons.campaign : Icons.campaign_outlined,
                      )
                    : _messageTile(
                        label: 'Today'.tr,
                        message: channel.messages[i],
                        icon: Icons.check_circle_outline,
                        iconColor: const Color(0xFF76f89f),
                      ),
                if (i != channel.messages.length - 1)
                  const SizedBox(height: 10),
              ],
          ],
        ],
      ),
    );
  }

  Widget _channelHeader(_MarketChannel channel, {required bool compact}) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                channel.title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: compact ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (channel.locked)
              const Icon(
                Icons.lock_outline,
                color: Color(0xFFFFD54F),
                size: 18,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          channel.description,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.visible,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        _metaRow(
          left: '@count subscribers'.trParams({
            'count': _formatInteger(channel.subscribers),
          }),
          right: channel.normalizedPriceLabel,
          rightColor: const Color(0xFF3aa6ff),
        ),
      ],
    );

    if (!compact) {
      return content;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0a2b52), Color(0xFF061b36)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: content,
    );
  }

  Widget _sectionContainer({
    required List<Color> gradientColors,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _lockedPanel({required String message, required String actionLabel}) {
    return GestureDetector(
      onTap: () => _showSnackBar('Upgrade flow coming soon'.tr),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF08264b), Color(0xFF061b36)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, color: Color(0xFFFFD54F), size: 34),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.lock, color: Color(0xFFFFD54F), size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageTile({
    required String label,
    required String message,
    required IconData icon,
    Color iconColor = const Color(0xFF3aa6ff),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF08264b), Color(0xFF061b36)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            overflow: TextOverflow.visible,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  overflow: TextOverflow.visible,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(
        message,
        style: GoogleFonts.poppins(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _metaRow({
    required String left,
    required String right,
    required Color rightColor,
  }) {
    return Row(
      children: [
        Text(
          left,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            right,
            textAlign: TextAlign.end,
            overflow: TextOverflow.visible,
            style: GoogleFonts.poppins(
              color: rightColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      width: double.infinity,
      height: 1,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _MarketChannel {
  final String key;
  final String title;
  final String description;
  final int subscribers;
  final String priceLabel;
  final bool locked;
  final List<String> messages;

  const _MarketChannel({
    required this.key,
    required this.title,
    required this.description,
    required this.subscribers,
    required this.priceLabel,
    required this.locked,
    required this.messages,
  });

  String get normalizedPriceLabel {
    if (priceLabel.startsWith('€')) {
      return 'EUR ${priceLabel.substring(1)}';
    }
    return priceLabel;
  }

  factory _MarketChannel.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    return _MarketChannel(
      key: _readString(json['key'], fallback: ''),
      title: _readString(json['title'], fallback: 'Market Channel'),
      description: _readString(json['description'], fallback: ''),
      subscribers: _readInt(json['subscribers']) ?? 0,
      priceLabel: _readString(json['priceLabel'], fallback: 'Free'),
      locked: json['locked'] == true,
      messages: rawMessages is List
          ? rawMessages.map((message) => message.toString()).toList()
          : <String>[],
    );
  }
}

List<dynamic> _readDataList(dynamic responseData) {
  if (responseData is Map) {
    final data = responseData['data'];
    if (data is List) {
      return data;
    }
  }
  if (responseData is List) {
    return responseData;
  }
  return <dynamic>[];
}

String _readString(dynamic value, {required String fallback}) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? fallback : text;
}

int? _readInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '');
}

String _formatInteger(int value) {
  return NumberFormat.decimalPattern(Get.locale?.languageCode).format(value);
}
