import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../src/core/constants/assets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
          child: SingleChildScrollView(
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
                _buildTitle('AI Market Analysis'),
                SizedBox(height: sectionSpacing),
                ..._buildMarketCards(cardRadius, size),
                SizedBox(height: sectionSpacing * 0.8),
                Center(
                  child: Text(
                    'Auto-refresh every 15 minutes',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: sectionSpacing * 1.5),
                _buildTitle('Connected Account'),
                SizedBox(height: sectionSpacing * 0.8),
                _buildConnectedCard(cardRadius),
                SizedBox(height: sectionSpacing * 1.3),
                _buildTitle('Community Performance'),
                SizedBox(height: sectionSpacing * 0.8),
                _buildCommunityCard(cardRadius),
                SizedBox(height: sectionSpacing * 1.3),
                _buildTitle('Automated Trading Robots'),
                SizedBox(height: sectionSpacing * 0.8),
                _buildRobotCard(
                  title: 'Premium Safe Robot',
                  subtitle: '2–6% monthly yield • 5% max drawdown',
                  buttonText: 'Discover Safe Robot',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0b9066), Color(0xFF0c6c87)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  buttonColor: const Color(0xFF1abc5b),
                  radius: cardRadius,
                ),
                SizedBox(height: sectionSpacing),
                _buildRobotCard(
                  title: 'Premium Aggressive Robot',
                  subtitle: '10–70% monthly yield • 15% max drawdown',
                  buttonText: 'Discover Aggressive Robot',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF80374f), Color(0xFF224e8b)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  buttonColor: const Color(0xFFde3d48),
                  radius: cardRadius,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final double iconSize = _clamp(MediaQuery.sizeOf(context).width * 0.1, 36, 48);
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
                color: Colors.black.withOpacity(0.25),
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
              errorBuilder: (_, __, ___) => Icon(
                Icons.all_inclusive,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'IfinityFX',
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
              color: Colors.black.withOpacity(0.2),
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

  List<Widget> _buildMarketCards(double radius, Size size) {
    final List<_MarketSignal> signals = [
      _MarketSignal(
        pair: 'XAUUSD',
        term: 'Short term',
        price: '2,045.30',
        change: '2,045.30',
        signal: 'Buy Signal',
        signalColor: const Color(0xFF6dd400),
        risk: '35/100',
        riskColor: const Color(0xFF37b2e9),
      ),
      _MarketSignal(
        pair: 'EURUSD',
        term: 'Medium term',
        price: '1.0875',
        change: '-0.4%',
        signal: 'Sell Signal',
        signalColor: const Color(0xFFe85b5b),
        risk: '65/100',
        riskColor: const Color(0xFFe25778),
      ),
      _MarketSignal(
        pair: 'BTCUSDT',
        term: 'Long term',
        price: '43,250',
        change: '+3.1%',
        signal: 'Buy Signal',
        signalColor: const Color(0xFF6dd400),
        risk: '45/100',
        riskColor: const Color(0xFF37b2e9),
      ),
      _MarketSignal(
        pair: 'NAS100',
        term: 'Short term',
        price: '16,234',
        change: '+0.2%',
        signal: 'Wait',
        signalColor: const Color(0xFFf6c343),
        risk: '50/100',
        riskColor: const Color(0xFF37b2e9),
      ),
    ];

    return signals
        .map(
          (s) => Padding(
            padding: EdgeInsets.only(bottom: size.height * 0.014),
            child: _buildMarketCard(s, radius),
          ),
        )
        .toList();
  }

  Widget _buildMarketCard(_MarketSignal signal, double radius) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0f3d76),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.blue.withOpacity(0.35), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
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
                  color: Colors.white.withOpacity(0.7),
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
                signal.signal,
                style: GoogleFonts.poppins(
                  color: signal.signalColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'Risk:',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

  Widget _buildConnectedCard(double radius) {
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
            color: Colors.black.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _connectedStat('Balance', '\$5,430.50')),
              Expanded(child: _connectedStat('Daily P&L', '16,234')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _connectedStat('Drawdown', '3.2%')),
              Expanded(child: _connectedStat('Open Positions', '3')),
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
            color: Colors.white.withOpacity(0.8),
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

  Widget _buildCommunityCard(double radius) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11354c),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.35), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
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
                  'This Week',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '+12.4%',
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
                  'Active Traders',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '1,247',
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
        border: Border.all(color: Colors.blue.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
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
              color: Colors.white.withOpacity(0.85),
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
                    color: Colors.black.withOpacity(0.25),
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

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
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
}
