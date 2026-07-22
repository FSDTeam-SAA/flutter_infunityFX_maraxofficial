import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:ifinityfx_maraxofficiel/feature/academy/presentation/screen/academy_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/analytics/presentation/screen/ai_chart_analyzer_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/chatBot/presentation/screen/ai_chatbot_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/market/presentation/screen/channel_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/market/presentation/screen/market_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/profile_screen.dart';
import 'home_screen.dart';

class BottomNavBarScreen extends StatefulWidget {
  const BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _menuExpanded = false;
  int? _selectedMenuIndex;
  late final AnimationController _menuController;

  late final List<_TabItem> _tabs = [
    _TabItem(icon: Icons.home_filled, label: 'Home', page: const HomeScreen()),
    _TabItem(
      icon: Icons.show_chart,
      label: 'Analytics',
      page: const AiChartAnalyzerScreen(),
    ),
    _TabItem(
      icon: Icons.menu,
      label: 'Menu',
      page: _PlaceholderPage(title: 'Menu'),
      isMenu: true,
    ),
    _TabItem(
      icon: Icons.smart_toy_outlined,
      label: 'Wallet',
      page: const AiChatbotScreen(),
    ),
    _TabItem(
      icon: Icons.bar_chart,
      label: 'Market',
      page: const MarketScreen(),
    ),
  ];

  final List<_MenuAction> _menuActions = const [
    _MenuAction(
      icon: Icons.school_outlined,
      label: 'Academy',
      page: AcademyScreen(),
    ),
    _MenuAction(
      icon: Icons.tv_outlined,
      label: ' Channel',
      page: ChannelScreen(),
    ),
    _MenuAction(
      icon: Icons.settings_outlined,
      label: 'Settings',
      page: ProfileScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double barHeight = _clamp(size.height * 0.08, 68, 92);
    final double iconSize = _clamp(size.width * 0.065, 22, 26);
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _tabs.map((t) => t.page).toList(),
          ),
          _buildMenuOverlay(size, barHeight, bottomInset),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset + 8,
            child: _buildFloatingNav(size, barHeight, iconSize),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingNav(Size size, double barHeight, double iconSize) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(barHeight),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: barHeight,
            decoration: BoxDecoration(
              color: const Color(0xFF0a111d).withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(barHeight),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                _tabs.length,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _buildNavIcon(
                    _tabs[index],
                    index == _currentIndex,
                    iconSize,
                    barHeight * 0.6,
                    onTap: () => _handleTabTap(index),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOverlay(Size size, double barHeight, double bottomInset) {
    final double overlayHeight = _clamp(size.height * 0.12, 88, 110);
    final double buttonSize = _clamp(size.width * 0.105, 36, 46);
    final List<double> angles = _computeAngles(_menuActions.length);

    if (_menuController.value == 0 && !_menuExpanded) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomInset + barHeight * 1.05,
      child: IgnorePointer(
        ignoring: !_menuExpanded,
        child: AnimatedBuilder(
          animation: _menuController,
          builder: (_, _) {
            final double progress = _menuController.value;
            final double eased = Curves.easeOutBack.transform(progress);
            final double radius = overlayHeight * 0.48 * (0.45 + 0.55 * eased);
            return Opacity(
              opacity: progress,
              child: Center(
                child: SizedBox(
                  height: overlayHeight,
                  width: size.width * 0.7,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      ...List.generate(_menuActions.length, (i) {
                        final double angle = angles[i];
                        final double dx = radius * math.cos(angle);
                        final double dy = radius * math.sin(angle);
                        final double scale = 0.6 + (progress * 0.4);
                        final bool highlight = _selectedMenuIndex == i;
                        return Transform.translate(
                          offset: Offset(dx, dy),
                          child: Transform.scale(
                            scale: scale,
                            child: _buildMenuAction(
                              _menuActions[i],
                              buttonSize,
                              highlight: highlight,
                              index: i,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuAction(
    _MenuAction action,
    double size, {
    bool highlight = false,
    required int index,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMenuIndex = index;
          _menuExpanded = false;
        });
        _menuController.reverse();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => action.page));
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: highlight
              ? const LinearGradient(
                  colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: highlight ? null : Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: highlight ? Colors.transparent : Colors.white38,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(action.icon, color: Colors.white),
      ),
    );
  }

  Widget _buildNavIcon(
    _TabItem action,
    bool selected,
    double iconSize,
    double itemSize, {
    required VoidCallback onTap,
  }) {
    final bool isMenu = action.isMenu;
    final bool isMenuActive = isMenu && _menuExpanded;
    final bool highlight = selected || isMenuActive;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: itemSize,
        height: itemSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: highlight
              ? const LinearGradient(
                  colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: highlight ? null : Colors.transparent,
          border: Border.all(
            color: highlight ? Colors.transparent : Colors.white24,
            width: 1,
          ),
        ),
        child: Icon(
          action.icon,
          color: highlight ? Colors.white : Colors.white.withValues(alpha: 0.8),
          size: iconSize,
        ),
      ),
    );
  }

  void _handleTabTap(int index) {
    final _TabItem tapped = _tabs[index];
    if (tapped.isMenu) {
      setState(() {
        _menuExpanded = !_menuExpanded;
        if (_menuExpanded) {
          _menuController.forward();
        } else {
          _menuController.reverse();
        }
      });
      return;
    }
    setState(() {
      _menuExpanded = false;
      _menuController.reverse();
      _currentIndex = index;
    });
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }

  List<double> _computeAngles(int count) {
    if (count == 1) return [-math.pi / 2];
    const double startDeg = -170;
    const double endDeg = -10;
    final double start = startDeg * math.pi / 180;
    final double end = endDeg * math.pi / 180;
    final double step = (end - start) / (count - 1);
    return List.generate(count, (i) => start + (step * i));
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  final Widget page;
  final bool isMenu;

  _TabItem({
    required this.icon,
    required this.label,
    required this.page,
    this.isMenu = false,
  });
}

class _PlaceholderPage extends StatelessWidget {
  final String title;
  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0c2c56), Color(0xFF081735)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Text(
          '@title Screen'.trParams({'title': title.tr}),
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MenuAction {
  final IconData icon;
  final String label;
  final Widget page;
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.page,
  });
}
