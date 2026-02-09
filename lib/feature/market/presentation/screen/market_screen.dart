import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  bool _alertsEnabled = false;
  int _tabIndex = 0; // 0 = News, 1 = Economic Calendar

  final List<_MarketMove> _summary = const [
    _MarketMove(label: 'Gold (XAUUSD)', change: 2.3),
    _MarketMove(label: 'EUR/USD', change: -0.4),
    _MarketMove(label: 'Bitcoin', change: 3.1),
  ];

  final List<_Story> _news = const [
    _Story(
      title: 'Gold Surges to New Highs Amid Fed Uncertainty',
      body: 'Gold prices jumped 2.3% as investors seek safe haven assets...',
      minutesAgo: 120,
      color: Colors.redAccent,
    ),
    _Story(
      title: 'EUR/USD Falls on ECB Rate Decision',
      body: 'The euro declined 0.4% against the dollar following',
      minutesAgo: 240,
      color: Colors.amber,
    ),
    _Story(
      title: 'Bitcoin Rallies Past \$43,000',
      body: 'Cryptocurrency markets show strength as Bitcoin gains 3.1%...',
      minutesAgo: 360,
      color: Colors.redAccent,
    ),
  ];

  final List<_Story> _calendar = const [
    _Story(
      title: 'NFP Report',
      body: 'Consensus 185k vs prior 199k. Watch USD pairs for volatility.',
      minutesAgo: 60,
      color: Colors.pinkAccent,
    ),
    _Story(
      title: 'ECB Press Conference',
      body: 'Rate guidance expected; EUR crosses may whipsaw on Q&A.',
      minutesAgo: 180,
      color: Colors.lightBlueAccent,
    ),
    _Story(
      title: 'US CPI Release',
      body: 'Core CPI expected at 3.8% YoY. Inflation surprise can move risk.',
      minutesAgo: 320,
      color: Colors.greenAccent,
    ),
  ];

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
          child: SingleChildScrollView(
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
                _summaryCard(),
                const SizedBox(height: 14),
                ..._activeStories().map(_storyCard),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'Analysis',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        _pillButton(
          label: 'Enable Alerts',
          icon: Icons.notifications_active_outlined,
          selected: _alertsEnabled,
          onTap: () {
            setState(() => _alertsEnabled = !_alertsEnabled);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _alertsEnabled ? 'Alerts enabled' : 'Alerts disabled',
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
            label: 'News Feed',
            selected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _pillButton(
            label: 'Economic Calendar',
            selected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1f7cc6), Color(0xFF155f9d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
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
            'Weekly Market Summary',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ..._summary.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      m.label,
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
                        m.change >= 0
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: m.change >= 0
                            ? const Color(0xFF76f89f)
                            : const Color(0xFFf16c6c),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${m.change >= 0 ? '+' : ''}${m.change.toStringAsFixed(1)}%',
                        style: GoogleFonts.poppins(
                          color: m.change >= 0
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
        border: Border.all(color: Colors.white.withOpacity(0.16)),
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
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.85),
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              _formatTimeAgo(story.minutesAgo),
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillButton({
    required String label,
    IconData? icon,
    bool selected = false,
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
                : Colors.white.withOpacity(0.15),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.24),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_Story> _activeStories() {
    return _tabIndex == 0 ? _news : _calendar;
  }

  String _formatTimeAgo(int minutesAgo) {
    if (minutesAgo < 60) return '$minutesAgo minutes ago';
    final int hours = (minutesAgo / 60).floor();
    return '$hours hours ago';
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _MarketMove {
  final String label;
  final double change;
  const _MarketMove({required this.label, required this.change});
}

class _Story {
  final String title;
  final String body;
  final int minutesAgo;
  final Color color;

  const _Story({
    required this.title,
    required this.body,
    required this.minutesAgo,
    required this.color,
  });
}
