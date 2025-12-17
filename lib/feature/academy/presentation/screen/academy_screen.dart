import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AcademyScreen extends StatefulWidget {
  const AcademyScreen({super.key});

  @override
  State<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends State<AcademyScreen> {
  final List<_Course> _courses = const [
    _Course(
      title: 'Trading Fundamentals',
      progress: 0.72,
      lessons: 10,
      duration: '2h 15m',
      status: CourseStatus.completed,
    ),
    _Course(
      title: 'Trading Fundamentals',
      progress: 0.58,
      lessons: 10,
      duration: '2h 15m',
      status: CourseStatus.inProgress,
    ),
    _Course(
      title: 'Trading Fundamentals',
      progress: 0.44,
      lessons: 10,
      duration: '2h 15m',
      status: CourseStatus.inProgress,
    ),
    _Course(
      title: 'Trading Fundamentals',
      progress: 0.32,
      lessons: 10,
      duration: '2h 15m',
      status: CourseStatus.locked,
    ),
  ];

  final List<_LeaderboardEntry> _leaderboard = const [
    _LeaderboardEntry(
      name: 'Alex M.',
      score: 0.95,
      asset: 'assets/images/academy/ranks/Frame.png',
    ),
    _LeaderboardEntry(
      name: 'Alex M.',
      score: 0.93,
      asset: 'assets/images/academy/ranks/Frame (1).png',
    ),
    _LeaderboardEntry(
      name: 'Alex M.',
      score: 0.92,
      asset: 'assets/images/academy/ranks/Frame (1).png',
    ),
    _LeaderboardEntry(
      name: '#4 You',
      score: 0.95,
      asset: 'assets/images/academy/ranks/blue.png',
    ),
  ];

  final List<_BadgeInfo> _badges = const [
    _BadgeInfo(
      label: 'Beginner Complete',
      asset: 'assets/images/academy/badges/🎓.png',
      backgroundColor: Color(0xFFF19C34),
      highlighted: true,
    ),
    _BadgeInfo(
      label: 'Knowledge Seeker',
      asset: 'assets/images/academy/badges/📚.png',
      backgroundColor: Color(0xFF3e5f87),
    ),
    _BadgeInfo(
      label: 'Expert Trader',
      asset: 'assets/images/academy/badges/⭐.png',
      backgroundColor: Color(0xFF3e5f87),
    ),
    _BadgeInfo(
      label: 'Master Trader',
      asset: 'assets/images/academy/badges/👑.png',
      backgroundColor: Color(0xFF3e5f87),
    ),
  ];

  final List<_QuickAction> _quickActions = const [
    _QuickAction(icon: Icons.home_filled, label: 'Home'),
    _QuickAction(icon: Icons.search, label: 'Discover'),
    _QuickAction(icon: Icons.notes_rounded, label: 'Feed', highlight: true),
    _QuickAction(icon: Icons.grid_view_rounded, label: 'Library'),
    _QuickAction(icon: Icons.insights_rounded, label: 'Stats'),
  ];

  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clamp(size.width * 0.052, 16, 22);
    final double bottomPadding = MediaQuery.of(context).padding.bottom;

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
          child: Stack(
            children: [
              Positioned(
                top: -120,
                right: -80,
                child: _blurredBlob(
                  180,
                  Colors.lightBlueAccent.withOpacity(0.08),
                ),
              ),
              Positioned(
                bottom: 80,
                left: -60,
                child: _blurredBlob(
                  180,
                  Colors.deepPurpleAccent.withOpacity(0.08),
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  18,
                  horizontalPadding,
                  140 + bottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(
                      'Trading Academy',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _tabs(),
                    const SizedBox(height: 16),
                    _progressCard(),
                    const SizedBox(height: 14),
                    ..._courses.map(
                      (course) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _courseCard(course),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Monthly Leaderboard',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _leaderboardCard(),
                    const SizedBox(height: 16),
                    Text(
                      'Your Badges',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _badgesRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    final List<String> tabs = ['News Feed', 'Economic Calendar'];
    final List<Widget> children = [];
    for (int index = 0; index < tabs.length; index++) {
      final bool selected = _activeTab == index;
      children.add(
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _activeTab = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 12),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        colors: [Color(0xFF11a4ff), Color(0xFF0c55be)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFF0f3f7b), Color(0xFF0b2f61)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  tabs[index],
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Row(children: children);
  }

  Widget _progressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0e94e9), Color(0xFF0c4cb8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Your Progress',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(Icons.emoji_events_rounded, color: Colors.amberAccent),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '65%',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          _progressBar(
            value: 0.65,
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep going! You are doing great 🎯',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.95),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _courseCard(_Course course) {
    final bool locked = course.status == CourseStatus.locked;
    final bool completed = course.status == CourseStatus.completed;
    final bool showCheck = completed;
    final IconData actionIcon = locked
        ? Icons.lock_outline
        : Icons.play_circle_outline;
    final List<Color> cardGradient = locked
        ? const [Color(0xFF123249), Color(0xFF0b233b)]
        : const [Color(0xFF10375d), Color(0xFF0c2749)];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cardGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _pill(
                label: 'PRO',
                colors: completed
                    ? const [Color(0xFF6e8c74), Color(0xFF3f5144)]
                    : locked
                    ? const [Color(0xFF7f2d2c), Color(0xFF511b1a)]
                    : const [Color(0xFF7f5f39), Color(0xFF4d3b24)],
              ),
              if (showCheck) ...[
                const SizedBox(width: 12),
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF59c477),
                  size: 22,
                ),
              ],
              const Spacer(),
              _circleButton(
                icon: actionIcon,
                size: 40,
                onTap: () {},
                iconColor: locked ? Colors.white : const Color(0xFFF6C63B),
                gradient: locked
                    ? const LinearGradient(
                        colors: [Color(0xFF7f2d2c), Color(0xFF511b1a)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFF11a4ff), Color(0xFF0c55be)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            course.title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _progressBar(
            value: locked ? course.progress * 0.6 : course.progress,
            backgroundColor: Colors.white.withOpacity(0.16),
          ),
          const SizedBox(height: 8),
          Text(
            '${course.lessons} lessons • ${course.duration}',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.75),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _leaderboardCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: List.generate(_leaderboard.length, (index) {
          final _LeaderboardEntry entry = _leaderboard[index];
          final Color iconColor = switch (index) {
            0 => const Color(0xFFf5c546),
            1 => const Color(0xFFf1736a),
            _ => const Color(0xFFf7a23b),
          };
          return Container(
            margin: EdgeInsets.only(
              bottom: index == _leaderboard.length - 1 ? 0 : 10,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF113c6a), Color(0xFF0c2a4f)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    entry.asset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            iconColor.withOpacity(0.9),
                            iconColor.withOpacity(0.6),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.name,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${(entry.score * 100).round()}%',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _badgesRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _badges
            .map(
              (badge) => Container(
                width: 120,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: badge.highlighted
                      ? const LinearGradient(
                          colors: [Color(0xFFEBAF09), Color(0xFFF87915)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: badge.highlighted
                      ? null
                      : (badge.backgroundColor ?? Colors.white).withOpacity(
                          0.18,
                        ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      badge.asset,
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      badge.label,
                      style: GoogleFonts.poppins(
                        color: badge.textColor ?? Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.visible,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // Widget _bottomNav() {
  //   final Size size = MediaQuery.sizeOf(context);
  //   final double barHeight = 82;
  //   final double buttonSize = 56;

  //   return Positioned(
  //     left: 0,
  //     right: 0,
  //     bottom: 8,
  //     child: SizedBox(
  //       height: 140,
  //       child: Stack(
  //         alignment: Alignment.bottomCenter,
  //         children: [
  //           Positioned(
  //             bottom: barHeight - 22,
  //             child: Container(
  //               width: size.width * 0.78,
  //               height: size.width * 0.42,
  //               decoration: const BoxDecoration(
  //                 gradient: RadialGradient(
  //                   colors: [Color(0x1A1a3d6c), Colors.transparent],
  //                   center: Alignment.bottomCenter,
  //                   radius: 0.9,
  //                 ),
  //               ),
  //             ),
  //           ),
  //           Positioned(
  //             bottom: barHeight + 8,
  //             child: SizedBox(
  //               width: size.width * 0.52,
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                 children: [
  //                   _circleButton(
  //                     icon: Icons.school,
  //                     onTap: () {},
  //                     size: 46,
  //                     color: Colors.white.withOpacity(0.08),
  //                   ),
  //                   _circleButton(
  //                     icon: Icons.settings,
  //                     onTap: () {},
  //                     size: 50,
  //                     gradient: const LinearGradient(
  //                       colors: [Color(0xFF11a4ff), Color(0xFF0c55be)],
  //                       begin: Alignment.topLeft,
  //                       end: Alignment.bottomRight,
  //                     ),
  //                   ),
  //                   _circleButton(
  //                     icon: Icons.calendar_today_outlined,
  //                     onTap: () {},
  //                     size: 46,
  //                     color: Colors.white.withOpacity(0.08),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           Positioned(
  //             bottom: barHeight - 20,
  //             child: Container(
  //               width: size.width * 0.7,
  //               height: size.width * 0.7,
  //               decoration: BoxDecoration(
  //                 gradient: RadialGradient(
  //                   colors: [
  //                     Colors.white.withOpacity(0.12),
  //                     Colors.transparent,
  //                   ],
  //                   center: Alignment.bottomCenter,
  //                   radius: 0.9,
  //                 ),
  //               ),
  //             ),
  //           ),
  //           Container(
  //             margin: EdgeInsets.symmetric(horizontal: size.width * 0.08),
  //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  //             decoration: BoxDecoration(
  //               color: Colors.white.withOpacity(0.06),
  //               borderRadius: BorderRadius.circular(barHeight),
  //               border: Border.all(color: Colors.white.withOpacity(0.2)),
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: Colors.black.withOpacity(0.3),
  //                   blurRadius: 18,
  //                   offset: const Offset(0, 12),
  //                 ),
  //               ],
  //             ),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: _quickActions
  //                   .map(
  //                     (action) => _circleButton(
  //                       icon: action.icon,
  //                       size: action.highlight ? buttonSize : buttonSize * 0.78,
  //                       gradient: action.highlight
  //                           ? const LinearGradient(
  //                               colors: [Color(0xFF11a4ff), Color(0xFF0c55be)],
  //                               begin: Alignment.topLeft,
  //                               end: Alignment.bottomRight,
  //                             )
  //                           : null,
  //                       color: action.highlight
  //                           ? null
  //                           : Colors.white.withOpacity(0.05),
  //                       onTap: () {},
  //                     ),
  //                   )
  //                   .toList(),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _pill({required String label, List<Color>? colors}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ?? const [Color(0xFF7f5f39), Color(0xFF4d3b24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    double size = 44,
    LinearGradient? gradient,
    Color? color,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: Colors.blue, size: size * 1),
    );
  }

  Widget _progressBar({required double value, required Color backgroundColor}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 10,
          width: double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            children: [
              Container(
                width: constraints.maxWidth * value.clamp(0, 1),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF6C63B), Color(0xFF3250ff)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _blurredBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 40)],
      ),
    );
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _Course {
  final String title;
  final double progress;
  final int lessons;
  final String duration;
  final CourseStatus status;

  const _Course({
    required this.title,
    required this.progress,
    required this.lessons,
    required this.duration,
    required this.status,
  });
}

enum CourseStatus { completed, inProgress, locked }

class _LeaderboardEntry {
  final String name;
  final double score;
  final String asset;
  const _LeaderboardEntry({
    required this.name,
    required this.score,
    required this.asset,
  });
}

class _BadgeInfo {
  final String label;
  final String asset;
  final Color? textColor;
  final Color? pillColor;
  final Color? backgroundColor;
  final bool highlighted;

  const _BadgeInfo({
    required this.label,
    required this.asset,
    this.textColor,
    this.pillColor,
    this.backgroundColor,
    this.highlighted = false,
  });
}

class _QuickAction {
  final IconData icon;
  final String label;
  final bool highlight;
  const _QuickAction({
    required this.icon,
    required this.label,
    this.highlight = false,
  });
}
