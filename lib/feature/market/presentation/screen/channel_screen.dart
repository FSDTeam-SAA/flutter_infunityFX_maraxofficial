import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChannelScreen extends StatefulWidget {
  const ChannelScreen({super.key});

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  bool _alertsEnabled = false;

  final List<_RobotUpdate> _safeUpdates = const [
    _RobotUpdate(
      label: 'Today',
      summary: 'Daily P&L: +2.4% | Trades: 3 wins, 1 loss | Drawdown: 3.2%',
    ),
    _RobotUpdate(
      label: 'Today',
      summary: 'Daily P&L: +1.8% | Trades: 2 wins, 0 losses | Drawdown: 2.1%',
    ),
  ];

  final List<_Announcement> _announcements = const [
    _Announcement(
      timeAgo: '2 days ago',
      message: 'New feature: AI Chart Analyzer now supports more indicators!',
      icon: Icons.campaign,
    ),
    _Announcement(
      timeAgo: '5 days ago',
      message: 'New feature: AI Chart Analyzer now supports more indicators!',
      icon: Icons.campaign_outlined,
    ),
  ];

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
          child: SingleChildScrollView(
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
                _vipSignalsCard(),
                const SizedBox(height: 16),
                _safeRobotCard(),
                const SizedBox(height: 16),
                _aggressiveRobotCard(),
                const SizedBox(height: 16),
                _announcementsCard(),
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
          'Markets',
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
        _showSnackBar(_alertsEnabled ? 'Alerts enabled' : 'Alerts disabled');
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
              color: Colors.black.withOpacity(0.22),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Manage Alerts',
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

  Widget _vipSignalsCard() {
    return _sectionContainer(
      gradientColors: const [Color(0xFF0b2f5d), Color(0xFF081f3c)],
      borderColor: const Color(0xFF1c71c7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _signalPreviewCard(),
          const SizedBox(height: 12),
          _lockedPanel(
            message: 'Unlock this channel to view messages',
            actionLabel: 'Upgrade to Premium',
          ),
        ],
      ),
    );
  }

  Widget _signalPreviewCard() {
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
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'VIP Signals',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.lock_outline,
                color: Color(0xFFFFD54F),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Premium trading signals with instant notifications',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.78),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          _metaRow(
            left: '1,247 subscribers',
            right: 'EUR 59/month',
            rightColor: const Color(0xFF3aa6ff),
          ),
        ],
      ),
    );
  }

  Widget _safeRobotCard() {
    return _sectionContainer(
      gradientColors: const [Color(0xFF0b2f5d), Color(0xFF08213e)],
      borderColor: const Color(0xFF2ac08a),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Safe Robot Results',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daily performance updates from Premium Safe Robot',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.72),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          _metaRow(
            left: '1,247 subscribers',
            right: 'Included with robot',
            rightColor: const Color(0xFF3aa6ff),
          ),
          const SizedBox(height: 12),
          _divider(),
          const SizedBox(height: 12),
          for (int i = 0; i < _safeUpdates.length; i++) ...[
            _resultTile(_safeUpdates[i]),
            if (i != _safeUpdates.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _aggressiveRobotCard() {
    return _sectionContainer(
      gradientColors: const [Color(0xFF0b2f5d), Color(0xFF081f3c)],
      borderColor: const Color(0xFF1c71c7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Aggressive Robot Results',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.lock_outline,
                color: Color(0xFFFFD54F),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Performance tracking for Premium Aggressive Robot.',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.72),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          _metaRow(
            left: '1,247 subscribers',
            right: 'Included with robot',
            rightColor: const Color(0xFF3aa6ff),
          ),
          const SizedBox(height: 12),
          _divider(),
          const SizedBox(height: 12),
          _lockedPanel(
            message: 'Unlock this channel to view messages',
            actionLabel: 'Upgrade to Premium',
          ),
        ],
      ),
    );
  }

  Widget _announcementsCard() {
    return _sectionContainer(
      gradientColors: const [Color(0xFF0b2f5d), Color(0xFF081f3c)],
      borderColor: const Color(0xFF1c71c7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Official Announcements',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Performance tracking for Premium Aggressive Robot.',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.72),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          _metaRow(
            left: '1,247 subscribers',
            right: 'Free',
            rightColor: const Color(0xFF3aa6ff),
          ),
          const SizedBox(height: 12),
          _divider(),
          const SizedBox(height: 12),
          for (int i = 0; i < _announcements.length; i++) ...[
            _announcementTile(_announcements[i]),
            if (i != _announcements.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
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
        border: Border.all(color: borderColor.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.24),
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
      onTap: () => _showSnackBar('Upgrade flow coming soon'),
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
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, color: Color(0xFFFFD54F), size: 34),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.78),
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

  Widget _resultTile(_RobotUpdate update) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF061e3a),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            update.label,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF76f89f),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  update.summary,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _announcementTile(_Announcement announcement) {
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
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            announcement.timeAgo,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(announcement.icon, color: const Color(0xFF3aa6ff), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  announcement.message,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
        ],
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
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          right,
          style: GoogleFonts.poppins(
            color: rightColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      width: double.infinity,
      height: 1,
      color: Colors.white.withOpacity(0.08),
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

class _RobotUpdate {
  final String label;
  final String summary;

  const _RobotUpdate({required this.label, required this.summary});
}

class _Announcement {
  final String timeAgo;
  final String message;
  final IconData icon;

  const _Announcement({
    required this.timeAgo,
    required this.message,
    required this.icon,
  });
}
