import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/language_selector.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';

import '../../../../src/core/constants/assets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _homeFuture;
  _HomeData? _lastHomeData;
  Timer? _autoRefreshTimer;
  bool _isBackgroundRefreshing = false;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHomeDataAndSchedule();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<_HomeData> _loadHomeData() async {
    final appPigeon = Get.find<AppPigeon>();
    final responses = await Future.wait([
      appPigeon.get(
        ApiEndpoints.marketInsights,
        query: {'symbols': 'XAUUSD,EURUSD,BTCUSDT,NAS100'},
      ),
      appPigeon.get(ApiEndpoints.marketConnectedAccount),
      appPigeon.get(ApiEndpoints.marketCommunityPerformance),
      appPigeon.get(ApiEndpoints.marketRobots),
    ]);

    return _HomeData.fromResponses(
      insights: _readDataMap(responses[0].data),
      connectedAccount: _readDataMap(responses[1].data),
      community: _readDataMap(responses[2].data),
      robots: _readDataList(responses[3].data),
    );
  }

  Future<_HomeData> _loadHomeDataAndSchedule() async {
    final data = await _loadHomeData();
    _scheduleAutoRefresh(data.autoRefreshSeconds);
    _lastHomeData = data;
    return data;
  }

  void _scheduleAutoRefresh(int seconds) {
    _autoRefreshTimer?.cancel();
    final safeSeconds = seconds.clamp(30, 86400);
    _autoRefreshTimer = Timer(Duration(seconds: safeSeconds), () {
      if (!mounted) return;
      unawaited(_runAutoRefresh());
    });
  }

  Future<void> _runAutoRefresh() async {
    if (_isBackgroundRefreshing) return;
    _isBackgroundRefreshing = true;

    try {
      final data = await _loadHomeData();
      if (!mounted) return;
      _scheduleAutoRefresh(data.autoRefreshSeconds);
      setState(() {
        _lastHomeData = data;
        _homeFuture = Future.value(data);
      });
    } catch (_) {
      if (mounted) {
        _scheduleAutoRefresh(_lastHomeData?.autoRefreshSeconds ?? 900);
      }
    } finally {
      _isBackgroundRefreshing = false;
    }
  }

  Future<void> _refresh() async {
    final nextFuture = _loadHomeDataAndSchedule();
    setState(() {
      _homeFuture = nextFuture;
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
    final double horizontalPadding = _clamp(size.width * 0.05, 16, 22);
    final double sectionSpacing = size.height * 0.02;
    final double cardRadius = 18;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0c2c56), Color(0xFF081735)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<_HomeData>(
            future: _homeFuture,
            builder: (context, snapshot) {
              final homeData = snapshot.data ?? _lastHomeData;

              if (snapshot.connectionState != ConnectionState.done &&
                  homeData == null) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF11B7FF)),
                );
              }

              if (homeData == null) {
                return _buildErrorState();
              }

              return RefreshIndicator(
                color: const Color(0xFF11B7FF),
                backgroundColor: const Color(0xFF0f3d76),
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    size.height * 0.02,
                    horizontalPadding,
                    size.height * 0.05,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      SizedBox(height: sectionSpacing * 1.3),
                      _buildTitle('AI Market Analysis'.tr),
                      SizedBox(height: sectionSpacing),
                      ..._buildMarketCards(
                        homeData.marketSignals,
                        cardRadius,
                        size,
                      ),
                      SizedBox(height: sectionSpacing * 0.8),
                      Center(
                        child: Text(
                          'Auto-refresh every @minutes minutes'.trParams({
                            'minutes': homeData.autoRefreshMinutes.toString(),
                          }),
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: sectionSpacing * 1.5),
                      _buildTitle('Connected Account'.tr),
                      SizedBox(height: sectionSpacing * 0.8),
                      _buildConnectedCard(
                        homeData.connectedAccount,
                        cardRadius,
                      ),
                      SizedBox(height: sectionSpacing * 1.3),
                      _buildTitle('Community Performance'.tr),
                      SizedBox(height: sectionSpacing * 0.8),
                      _buildCommunityCard(
                        homeData.communityPerformance,
                        cardRadius,
                      ),
                      SizedBox(height: sectionSpacing * 1.3),
                      _buildTitle('Automated Trading Robots'.tr),
                      SizedBox(height: sectionSpacing * 0.8),
                      ..._buildRobotCards(
                        homeData.robots,
                        cardRadius,
                        sectionSpacing,
                      ),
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, color: Color(0xFF7FE6FF), size: 42),
            const SizedBox(height: 14),
            Text(
              'Home data could not load'.tr,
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
                  _homeFuture = _loadHomeData();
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

  Widget _buildHeader(BuildContext context) {
    final double iconSize = _clamp(
      MediaQuery.sizeOf(context).width * 0.1,
      36,
      48,
    );
    return Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [Color(0xFF1c73c9), Color(0xFF0e4585)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              Assets.appLogo,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.all_inclusive,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'ifinityfx',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFDDFDFF),
            shadows: const [
              Shadow(
                color: Color(0x807FE6FF),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        const Spacer(),
        const LanguageSelectorButton(iconColor: Color(0xFFDDFDFF)),
        const SizedBox(width: 2),
        _buildProButton(),
      ],
    );
  }

  Widget _buildProButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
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

  Widget _buildTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  List<Widget> _buildMarketCards(
    List<_MarketSignal> signals,
    double radius,
    Size size,
  ) {
    if (signals.isEmpty) {
      return [_emptyCard('No market signals available yet.'.tr, radius)];
    }

    return signals
        .map(
          (signal) => Padding(
            padding: EdgeInsets.only(bottom: size.height * 0.014),
            child: _buildMarketCard(signal, radius),
          ),
        )
        .toList();
  }

  Widget _buildMarketCard(_MarketSignal signal, double radius) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0f3d76),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.35),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                signal.pair,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              Text(
                signal.price,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                signal.term,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                signal.change,
                style: GoogleFonts.poppins(
                  color: signal.change.startsWith('-')
                      ? Colors.redAccent
                      : Colors.greenAccent,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                signal.signal == 'Sell Signal'
                    ? Icons.trending_down
                    : signal.signal == 'Wait'
                    ? Icons.remove
                    : Icons.trending_up,
                color: signal.signalColor,
                size: 22,
              ),
              const SizedBox(width: 6),
              Text(
                signal.signal.tr,
                style: GoogleFonts.poppins(
                  color: signal.signalColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'Risk:'.tr,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0c6c87),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  signal.risk,
                  style: GoogleFonts.poppins(
                    color: signal.riskColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedCard(_ConnectedAccount account, double radius) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!account.hasConnectedAccount) ...[
            Text(
              'No account connected'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(child: _connectedStat('Balance'.tr, account.balance)),
              Expanded(child: _connectedStat('Daily P&L'.tr, account.dailyPnl)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _connectedStat('Drawdown'.tr, account.drawdown)),
              Expanded(
                child: _connectedStat(
                  'Open Positions'.tr,
                  account.openPositions,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _connectedStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildCommunityCard(_CommunityPerformance community, double radius) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11354c),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.blueGrey.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  community.period.tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  community.performancePercent,
                  style: GoogleFonts.poppins(
                    color: Colors.greenAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Traders'.tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  community.activeTraders,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRobotCards(
    List<_RobotProduct> robots,
    double radius,
    double spacing,
  ) {
    if (robots.isEmpty) {
      return [_emptyCard('No trading robots available yet.'.tr, radius)];
    }

    return List.generate(robots.length, (index) {
      final robot = robots[index];
      final isAggressive =
          robot.riskProfile.toLowerCase().contains('high') ||
          robot.name.toLowerCase().contains('aggressive');
      return Padding(
        padding: EdgeInsets.only(
          bottom: index == robots.length - 1 ? 0 : spacing,
        ),
        child: _buildRobotCard(
          title: robot.name.tr,
          subtitle: robot.subtitle,
          buttonText: robot.cta.tr,
          gradient: LinearGradient(
            colors: isAggressive
                ? const [Color(0xFF80374f), Color(0xFF224e8b)]
                : const [Color(0xFF0b9066), Color(0xFF0c6c87)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          buttonColor: isAggressive
              ? const Color(0xFFde3d48)
              : const Color(0xFF1abc5b),
          radius: radius,
        ),
      );
    });
  }

  Widget _buildRobotCard({
    required String title,
    required String subtitle,
    required String buttonText,
    required Gradient gradient,
    required Color buttonColor,
    required double radius,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: buttonColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: TextButton(
                onPressed: () {},
                child: Text(
                  buttonText,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String message, double radius) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0f3d76),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.35),
          width: 1.2,
        ),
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

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _HomeData {
  final List<_MarketSignal> marketSignals;
  final int autoRefreshSeconds;
  final int autoRefreshMinutes;
  final _ConnectedAccount connectedAccount;
  final _CommunityPerformance communityPerformance;
  final List<_RobotProduct> robots;

  const _HomeData({
    required this.marketSignals,
    required this.autoRefreshSeconds,
    required this.autoRefreshMinutes,
    required this.connectedAccount,
    required this.communityPerformance,
    required this.robots,
  });

  factory _HomeData.fromResponses({
    required Map<String, dynamic> insights,
    required Map<String, dynamic> connectedAccount,
    required Map<String, dynamic> community,
    required List<dynamic> robots,
  }) {
    final items = insights['items'];
    final signals = items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    _MarketSignal.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <_MarketSignal>[];
    final refreshSeconds = _readInt(insights['autoRefreshSeconds']) ?? 900;

    return _HomeData(
      marketSignals: signals,
      autoRefreshSeconds: refreshSeconds.clamp(30, 86400),
      autoRefreshMinutes: (refreshSeconds / 60).round().clamp(1, 999),
      connectedAccount: _ConnectedAccount.fromJson(connectedAccount),
      communityPerformance: _CommunityPerformance.fromJson(community),
      robots: robots
          .whereType<Map>()
          .map(
            (item) => _RobotProduct.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class _MarketSignal {
  final String pair;
  final String term;
  final String price;
  final String change;
  final String signal;
  final Color signalColor;
  final String risk;
  final Color riskColor;

  _MarketSignal({
    required this.pair,
    required this.term,
    required this.price,
    required this.change,
    required this.signal,
    required this.signalColor,
    required this.risk,
    required this.riskColor,
  });

  factory _MarketSignal.fromJson(Map<String, dynamic> json) {
    final signal = _readString(json['signal'], fallback: 'Wait');
    final changePercent = _readDouble(json['changePercent']) ?? 0;
    final riskScore = (_readInt(json['riskScore']) ?? 0).clamp(0, 100);

    return _MarketSignal(
      pair: _readString(json['symbol'], fallback: 'N/A'),
      term: _readString(json['horizon'], fallback: 'Short term'),
      price: _formatPrice(_readDouble(json['price'])),
      change: _formatPercent(changePercent),
      signal: signal,
      signalColor: _signalColor(signal),
      risk: '$riskScore/100',
      riskColor: _riskColor(riskScore),
    );
  }
}

class _ConnectedAccount {
  final bool hasConnectedAccount;
  final String balance;
  final String dailyPnl;
  final String drawdown;
  final String openPositions;

  const _ConnectedAccount({
    required this.hasConnectedAccount,
    required this.balance,
    required this.dailyPnl,
    required this.drawdown,
    required this.openPositions,
  });

  factory _ConnectedAccount.fromJson(Map<String, dynamic> json) {
    final dailyPnl = _readDouble(json['dailyPnl']) ?? 0;
    return _ConnectedAccount(
      hasConnectedAccount: json['hasConnectedAccount'] == true,
      balance: '\$${_formatNumber(_readDouble(json['balance']) ?? 0)}',
      dailyPnl: '${dailyPnl >= 0 ? '+' : ''}${_formatNumber(dailyPnl)}',
      drawdown: '${_formatNumber(_readDouble(json['drawdown']) ?? 0)}%',
      openPositions: _formatInteger(_readInt(json['openPositions']) ?? 0),
    );
  }
}

class _CommunityPerformance {
  final String period;
  final String activeTraders;
  final String performancePercent;

  const _CommunityPerformance({
    required this.period,
    required this.activeTraders,
    required this.performancePercent,
  });

  factory _CommunityPerformance.fromJson(Map<String, dynamic> json) {
    final performance = _readDouble(json['performancePercent']) ?? 0;
    return _CommunityPerformance(
      period: _readString(json['period'], fallback: 'This Week'),
      activeTraders: _formatInteger(_readInt(json['activeTraders']) ?? 0),
      performancePercent: _formatPercent(performance),
    );
  }
}

class _RobotProduct {
  final String name;
  final String riskProfile;
  final String expectedMonthlyYield;
  final String maxDrawdown;
  final String cta;

  const _RobotProduct({
    required this.name,
    required this.riskProfile,
    required this.expectedMonthlyYield,
    required this.maxDrawdown,
    required this.cta,
  });

  String get subtitle => '@yield monthly yield - @drawdown max drawdown'
      .trParams({'yield': expectedMonthlyYield, 'drawdown': maxDrawdown});

  factory _RobotProduct.fromJson(Map<String, dynamic> json) {
    return _RobotProduct(
      name: _readString(json['name'], fallback: 'Trading Robot'),
      riskProfile: _readString(json['riskProfile'], fallback: 'Moderate'),
      expectedMonthlyYield: _readString(
        json['expectedMonthlyYield'],
        fallback: '0%',
      ),
      maxDrawdown: _readString(json['maxDrawdown'], fallback: '0%'),
      cta: _readString(json['cta'], fallback: 'Discover Robot'),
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

double? _readDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString().replaceAll(',', '') ?? '');
}

Color _signalColor(String signal) {
  if (signal.toLowerCase().contains('sell')) {
    return const Color(0xFFe85b5b);
  }
  if (signal.toLowerCase().contains('wait')) {
    return const Color(0xFFf6c343);
  }
  return const Color(0xFF6dd400);
}

Color _riskColor(int riskScore) {
  if (riskScore >= 60) {
    return const Color(0xFFe25778);
  }
  return const Color(0xFF37b2e9);
}

String _formatPercent(num value) {
  final formatted = NumberFormat.decimalPattern(Get.locale?.languageCode)
    ..minimumFractionDigits = 1
    ..maximumFractionDigits = 1;
  return '${value >= 0 ? '+' : ''}${formatted.format(value)}%';
}

String _formatPrice(double? value) {
  if (value == null) {
    return '--';
  }
  final decimals = value.abs() < 10 ? 4 : 2;
  return _formatNumber(value, decimals: decimals);
}

String _formatNumber(num value, {int decimals = 2}) {
  return NumberFormat.decimalPattern(
    Get.locale?.languageCode,
  ).format(double.parse(value.toStringAsFixed(decimals)));
}

String _formatInteger(int value) {
  return NumberFormat.decimalPattern(Get.locale?.languageCode).format(value);
}
