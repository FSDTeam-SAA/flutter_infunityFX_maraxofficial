import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:intl/intl.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  late Future<_AnalysisData> _analysisFuture;
  bool _alertsEnabled = false;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _analysisFuture = _loadAnalysisData();
  }

  Future<_AnalysisData> _loadAnalysisData() async {
    final appPigeon = Get.find<AppPigeon>();
    final responses = await Future.wait([
      appPigeon.get(
        ApiEndpoints.analysisWeeklySummary,
        query: {'symbols': 'XAUUSD,EURUSD,BTCUSDT'},
      ),
      appPigeon.get(ApiEndpoints.analysisNewsFeed, query: {'limit': 10}),
      appPigeon.get(
        ApiEndpoints.analysisEconomicCalendar,
        query: {'country': 'US', 'limit': 20},
      ),
    ]);

    debugPrint('Analysis weekly-summary response: ${responses[0].data}');
    debugPrint('Analysis news-feed response: ${responses[1].data}');
    debugPrint('Analysis economic-calendar response: ${responses[2].data}');

    return _AnalysisData.fromResponses(
      weeklySummary: _readDataMap(responses[0].data),
      newsFeed: _readDataMap(responses[1].data),
      calendar: _readDataMap(responses[2].data),
    );
  }

  Future<void> _refresh() async {
    final nextFuture = _loadAnalysisData();
    setState(() {
      _analysisFuture = nextFuture;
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
    final double horizontalPadding = _clamp(size.width * 0.055, 18, 24);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF102b53), Color(0xFF0a1c36)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<_AnalysisData>(
            future: _analysisFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF11B7FF)),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return _errorState();
              }

              final analysisData = snapshot.data!;
              final stories = _tabIndex == 0
                  ? analysisData.news
                  : analysisData.calendarEvents;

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
                    22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      _buildControls(),
                      const SizedBox(height: 14),
                      _summaryCard(analysisData.summary),
                      const SizedBox(height: 14),
                      if (stories.isEmpty)
                        _emptyCard(
                          _tabIndex == 0
                              ? 'No market news available yet.'.tr
                              : 'No economic calendar events available yet.'.tr,
                        )
                      else
                        ...stories.map(_storyCard),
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
            const Icon(Icons.query_stats, color: Color(0xFF7FE6FF), size: 44),
            const SizedBox(height: 14),
            Text(
              'Analysis data could not load'.tr,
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
                  _analysisFuture = _loadAnalysisData();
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
        Text(
          'Analysis'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        _pillButton(
          label: 'Enable Alerts'.tr,
          icon: Icons.notifications_active_outlined,
          selected: _alertsEnabled,
          onTap: () {
            setState(() => _alertsEnabled = !_alertsEnabled);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  (_alertsEnabled ? 'Alerts enabled' : 'Alerts disabled').tr,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Expanded(
          child: _pillButton(
            label: 'News Feed'.tr,
            selected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _pillButton(
            label: 'Economic Calendar'.tr,
            compactText: true,
            selected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(List<_MarketMove> summary) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1f7cc6), Color(0xFF155f9d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Market Summary'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (summary.isEmpty)
            Text(
              'No summary available yet.'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            ...summary.map(
              (move) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        move.label,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          move.change >= 0
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: move.change >= 0
                              ? const Color(0xFF76f89f)
                              : const Color(0xFFf16c6c),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatPercent(move.change),
                          style: GoogleFonts.poppins(
                            color: move.change >= 0
                                ? const Color(0xFF76f89f)
                                : const Color(0xFFf16c6c),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _storyCard(_Story story) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0f2b52), Color(0xFF0d2243)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: story.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  story.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              story.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              story.timeLabel,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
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
        gradient: const LinearGradient(
          colors: [Color(0xFF0f2b52), Color(0xFF0d2243)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Text(
        message,
        style: GoogleFonts.poppins(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _pillButton({
    required String label,
    IconData? icon,
    bool selected = false,
    bool compactText = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: selected
                ? const [Color(0xFF1ac0ff), Color(0xFF0a7bd6)]
                : const [Color(0xFF144b89), Color(0xFF0f335e)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.15),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.24),
                    blurRadius: 14,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: compactText ? 2 : 1,
                overflow: TextOverflow.visible,
                softWrap: compactText,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: compactText ? 13.5 : 15,
                  height: compactText ? 1.15 : null,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _AnalysisData {
  final List<_MarketMove> summary;
  final List<_Story> news;
  final List<_Story> calendarEvents;

  const _AnalysisData({
    required this.summary,
    required this.news,
    required this.calendarEvents,
  });

  factory _AnalysisData.fromResponses({
    required Map<String, dynamic> weeklySummary,
    required Map<String, dynamic> newsFeed,
    required Map<String, dynamic> calendar,
  }) {
    return _AnalysisData(
      summary: _readList(weeklySummary['symbols'])
          .whereType<Map>()
          .map((item) => _MarketMove.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      news: _readList(newsFeed['items'])
          .whereType<Map>()
          .map((item) => _Story.fromNewsJson(Map<String, dynamic>.from(item)))
          .toList(),
      calendarEvents: _readList(calendar['items'])
          .whereType<Map>()
          .map(
            (item) => _Story.fromCalendarJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class _MarketMove {
  final String label;
  final double change;

  const _MarketMove({required this.label, required this.change});

  factory _MarketMove.fromJson(Map<String, dynamic> json) {
    return _MarketMove(
      label: _readString(json['name'] ?? json['symbol'], fallback: 'Market'),
      change: _readDouble(json['changePercent']) ?? 0,
    );
  }
}

class _Story {
  final String title;
  final String body;
  final String timeLabel;
  final Color color;

  const _Story({
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.color,
  });

  factory _Story.fromNewsJson(Map<String, dynamic> json) {
    final title = _readString(json['title'], fallback: 'Market news');
    final sentiment = _readString(json['sentiment'], fallback: 'Neutral');
    return _Story(
      title: title,
      body: _readString(json['summary'], fallback: ''),
      timeLabel: _timeAgo(json['publishedAt']),
      color: _sentimentColor(sentiment),
    );
  }

  factory _Story.fromCalendarJson(Map<String, dynamic> json) {
    final impact = _readString(json['impact'], fallback: 'Medium');
    return _Story(
      title: _readString(json['event'], fallback: 'Economic event'),
      body:
          'Forecast: ${_readString(json['forecast'], fallback: 'N/A')} | Previous: ${_readString(json['previous'], fallback: 'N/A')}',
      timeLabel:
          '${_readString(json['date'], fallback: 'Today')} ${_readString(json['time'], fallback: '')}'
              .trim(),
      color: _impactColor(impact),
    );
  }
}

Map<String, dynamic> _readDataMap(dynamic responseData) {
  if (responseData is Map) {
    final map = Map<String, dynamic>.from(responseData);
    final data = map['data'];
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return map;
  }
  return <String, dynamic>{};
}

List<dynamic> _readList(dynamic value) {
  if (value is List) {
    return value;
  }
  return <dynamic>[];
}

String _readString(dynamic value, {required String fallback}) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? fallback : text;
}

double? _readDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString().replaceAll(',', '') ?? '');
}

String _formatPercent(double value) {
  final formatted = NumberFormat('0.0', Get.locale?.languageCode).format(value);
  return '${value >= 0 ? '+' : ''}$formatted%';
}

String _timeAgo(dynamic publishedAt) {
  final parsed = DateTime.tryParse(publishedAt?.toString() ?? '');
  if (parsed == null) {
    return 'Recently'.tr;
  }
  final difference = DateTime.now().difference(parsed);
  if (difference.inMinutes < 60) {
    return '@count minutes ago'.trParams({
      'count': difference.inMinutes.clamp(1, 59).toString(),
    });
  }
  if (difference.inHours < 24) {
    return '@count hours ago'.trParams({
      'count': difference.inHours.toString(),
    });
  }
  return '@count days ago'.trParams({'count': difference.inDays.toString()});
}

Color _sentimentColor(String sentiment) {
  final normalized = sentiment.toLowerCase();
  if (normalized.contains('bear') || normalized.contains('negative')) {
    return Colors.redAccent;
  }
  if (normalized.contains('bull') || normalized.contains('positive')) {
    return Colors.greenAccent;
  }
  return Colors.amber;
}

Color _impactColor(String impact) {
  final normalized = impact.toLowerCase();
  if (normalized.contains('high')) {
    return Colors.redAccent;
  }
  if (normalized.contains('low')) {
    return Colors.greenAccent;
  }
  return Colors.lightBlueAccent;
}
