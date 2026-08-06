import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';

class AcademyScreen extends StatefulWidget {
  const AcademyScreen({super.key});

  @override
  State<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends State<AcademyScreen> {
  late Future<_AcademyData> _academyFuture;
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    _academyFuture = _loadAcademyData();
  }

  Future<_AcademyData> _loadAcademyData() async {
    final appPigeon = Get.find<AppPigeon>();
    final responses = await Future.wait([
      appPigeon.get(ApiEndpoints.academyCourses, query: {'limit': 50}),
      appPigeon.get(ApiEndpoints.academyMyCourses),
      appPigeon.get(ApiEndpoints.academyLeaderboard),
      appPigeon.get(ApiEndpoints.academyBadges),
      appPigeon.get(
        ApiEndpoints.analysisEconomicCalendar,
        query: {'country': 'US', 'limit': 5},
      ),
    ]);

    return _AcademyData.fromResponses(
      coursesPayload: _readDataMap(responses[0].data),
      myCoursesPayload: _readDataList(responses[1].data),
      leaderboardPayload: _readDataList(responses[2].data),
      badgesPayload: _readDataList(responses[3].data),
      calendarPayload: _readNestedItems(responses[4].data),
    );
  }

  Future<void> _refresh() async {
    final nextFuture = _loadAcademyData();
    setState(() {
      _academyFuture = nextFuture;
    });
    try {
      await nextFuture;
    } catch (_) {
      // FutureBuilder owns the visible error state.
    }
  }

  Future<void> _buyCourse(_Course course) async {
    try {
      await Get.find<AppPigeon>().post(
        ApiEndpoints.buyAcademyCourse(course.id),
      );
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Course unlocked'.tr)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not unlock this course'.tr)),
      );
    }
  }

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
          child: FutureBuilder<_AcademyData>(
            future: _academyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF11B7FF)),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return _errorState();
              }

              final academyData = snapshot.data!;
              return RefreshIndicator(
                color: const Color(0xFF11B7FF),
                backgroundColor: const Color(0xFF0f3d76),
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                      _buildHeader(),
                      const SizedBox(height: 14),
                      _tabs(),
                      const SizedBox(height: 16),
                      _tabContent(academyData),
                      const SizedBox(height: 16),
                      _progressCard(academyData.progressPercent),
                      const SizedBox(height: 14),
                      ..._courseCards(academyData.courses),
                      const SizedBox(height: 10),
                      _sectionTitle('Monthly Leaderboard'.tr),
                      const SizedBox(height: 12),
                      _leaderboardCard(academyData.leaderboard),
                      const SizedBox(height: 16),
                      _sectionTitle('Your Badges'.tr),
                      const SizedBox(height: 12),
                      _badgesRow(academyData.badges),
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
            const Icon(
              Icons.school_outlined,
              color: Color(0xFF7FE6FF),
              size: 44,
            ),
            const SizedBox(height: 14),
            Text(
              'Academy data could not load'.tr,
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
                  _academyFuture = _loadAcademyData();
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
        Expanded(
          child: Text(
            'Trading Academy'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabs() {
    final List<String> tabs = ['News Feed', 'Economic Calendar'];
    return Row(
      children: List.generate(tabs.length, (index) {
        final bool selected = _activeTab == index;
        return Expanded(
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
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  tabs[index].tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _tabContent(_AcademyData academyData) {
    if (_activeTab == 1) {
      return _economicCalendarCard(academyData.calendarEvents);
    }

    return _emptyCard(
      'News Feed is available from the market analysis API. Select Economic Calendar to view upcoming events.'
          .tr,
    );
  }

  Widget _economicCalendarCard(List<_CalendarEvent> events) {
    if (events.isEmpty) {
      return _emptyCard('No economic calendar events available yet.'.tr);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: List.generate(events.length, (index) {
          final event = events[index];
          return Container(
            margin: EdgeInsets.only(
              bottom: index == events.length - 1 ? 0 : 10,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF113c6a), Color(0xFF0c2a4f)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: _impactColor(event.impact).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        event.time,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.country,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.event,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '@date - Forecast: @forecast'.trParams({
                          'date': event.date.tr,
                          'forecast': event.forecast,
                        }),
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Previous: @value'.trParams({'value': event.previous}),
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _pill(
                  label: event.impact.tr,
                  colors: [
                    _impactColor(event.impact),
                    _impactColor(event.impact).withValues(alpha: 0.58),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _progressCard(double progressPercent) {
    final progress = (progressPercent / 100).clamp(0.0, 1.0);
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
            color: Colors.black.withValues(alpha: 0.25),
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
                'Your Progress'.tr,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.9),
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
            '${progressPercent.round()}%',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          _progressBar(
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 8),
          Text(
            (progressPercent <= 0
                    ? 'Start your first course today'
                    : 'Keep going. You are doing great.')
                .tr,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _courseCards(List<_Course> courses) {
    if (courses.isEmpty) {
      return [_emptyCard('No academy courses available yet.'.tr)];
    }

    return courses
        .map(
          (course) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _courseCard(course),
          ),
        )
        .toList();
  }

  Widget _courseCard(_Course course) {
    final bool locked = course.status == CourseStatus.locked;
    final bool completed = course.status == CourseStatus.completed;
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
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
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
                label: (course.isPro ? 'PRO' : 'FREE').tr,
                colors: completed
                    ? const [Color(0xFF6e8c74), Color(0xFF3f5144)]
                    : locked
                    ? const [Color(0xFF7f2d2c), Color(0xFF511b1a)]
                    : const [Color(0xFF7f5f39), Color(0xFF4d3b24)],
              ),
              if (completed) ...[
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
                onTap: locked ? () => _buyCourse(course) : () {},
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
            course.title.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _progressBar(
            value: locked ? course.progress * 0.6 : course.progress,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
          ),
          const SizedBox(height: 8),
          Text(
            '@count lessons - @duration'.trParams({
              'count': course.lessons.toString(),
              'duration': course.duration,
            }),
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _leaderboardCard(List<_LeaderboardEntry> leaderboard) {
    if (leaderboard.isEmpty) {
      return _emptyCard('No leaderboard data yet.'.tr);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: List.generate(leaderboard.length, (index) {
          final entry = leaderboard[index];
          final Color iconColor = switch (index) {
            0 => const Color(0xFFf5c546),
            1 => const Color(0xFFf1736a),
            _ => const Color(0xFFf7a23b),
          };
          return Container(
            margin: EdgeInsets.only(
              bottom: index == leaderboard.length - 1 ? 0 : 10,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF113c6a), Color(0xFF0c2a4f)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    entry.asset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            iconColor.withValues(alpha: 0.9),
                            iconColor.withValues(alpha: 0.6),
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
                  '${entry.score.round()}%',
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

  Widget _badgesRow(List<_BadgeInfo> badges) {
    if (badges.isEmpty) {
      return _emptyCard('No badges unlocked yet.'.tr);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: badges
            .map(
              (badge) => Container(
                width: 120,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: badge.unlocked
                      ? const LinearGradient(
                          colors: [Color(0xFFEBAF09), Color(0xFFF87915)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: badge.unlocked
                      ? null
                      : const Color(0xFF3e5f87).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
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
                      errorBuilder: (_, _, _) => Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      badge.label.tr,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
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

  Widget _emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(
        message,
        style: GoogleFonts.poppins(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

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
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          gradient: gradient,
        ),
        child: Icon(icon, color: iconColor ?? Colors.white, size: size * 0.72),
      ),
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

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }
}

class _AcademyData {
  final List<_Course> courses;
  final List<_LeaderboardEntry> leaderboard;
  final List<_BadgeInfo> badges;
  final List<_CalendarEvent> calendarEvents;
  final double progressPercent;

  const _AcademyData({
    required this.courses,
    required this.leaderboard,
    required this.badges,
    required this.calendarEvents,
    required this.progressPercent,
  });

  factory _AcademyData.fromResponses({
    required Map<String, dynamic> coursesPayload,
    required List<dynamic> myCoursesPayload,
    required List<dynamic> leaderboardPayload,
    required List<dynamic> badgesPayload,
    required List<dynamic> calendarPayload,
  }) {
    final rawCourses = coursesPayload['courses'];
    final courses = rawCourses is List
        ? rawCourses
              .whereType<Map>()
              .map((item) => _Course.fromJson(Map<String, dynamic>.from(item)))
              .toList()
        : <_Course>[];

    final enrolledProgress = myCoursesPayload
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final enrollment = map['enrollment'];
          if (enrollment is Map) {
            return _readDouble(enrollment['progressPercent']) ?? 0;
          }
          return 0.0;
        })
        .where((value) => value > 0)
        .toList();

    final visibleProgress = enrolledProgress.isNotEmpty
        ? enrolledProgress.reduce((a, b) => a + b) / enrolledProgress.length
        : _averageCourseProgress(courses);

    return _AcademyData(
      courses: courses,
      leaderboard: leaderboardPayload
          .whereType<Map>()
          .map(
            (item) =>
                _LeaderboardEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      badges: badgesPayload
          .whereType<Map>()
          .map((item) => _BadgeInfo.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      calendarEvents: calendarPayload
          .whereType<Map>()
          .map(
            (item) => _CalendarEvent.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      progressPercent: visibleProgress.clamp(0, 100),
    );
  }
}

class _Course {
  final String id;
  final String title;
  final double progress;
  final int lessons;
  final String duration;
  final CourseStatus status;
  final bool isPro;

  const _Course({
    required this.id,
    required this.title,
    required this.progress,
    required this.lessons,
    required this.duration,
    required this.status,
    required this.isPro,
  });

  factory _Course.fromJson(Map<String, dynamic> json) {
    final enrollment = json['enrollment'] is Map
        ? Map<String, dynamic>.from(json['enrollment'] as Map)
        : null;
    final progressPercent = _readDouble(enrollment?['progressPercent']) ?? 0;
    final enrollmentStatus = _readString(enrollment?['status'], fallback: '');
    final isPro =
        json['isPro'] == true || (_readDouble(json['price']) ?? 0) > 0;
    final hasEnrollment = enrollment != null;

    final status = enrollmentStatus == 'completed' || progressPercent >= 100
        ? CourseStatus.completed
        : isPro && !hasEnrollment
        ? CourseStatus.locked
        : CourseStatus.inProgress;

    return _Course(
      id: _readString(json['_id'] ?? json['id'], fallback: ''),
      title: _readString(json['title'], fallback: 'Academy Course'),
      progress: (progressPercent / 100).clamp(0.0, 1.0),
      lessons:
          _readInt(json['lessonsCount']) ?? _readLessonsCount(json['lessons']),
      duration: _readString(json['durationLabel'], fallback: '0h 0m'),
      status: status,
      isPro: isPro,
    );
  }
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

  factory _LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return _LeaderboardEntry(
      name: _readString(json['name'], fallback: 'Trader'),
      score: _readDouble(json['score']) ?? 0,
      asset: _rankAsset(_readInt(json['completedCourses']) ?? 0),
    );
  }
}

class _BadgeInfo {
  final String label;
  final String asset;
  final bool unlocked;

  const _BadgeInfo({
    required this.label,
    required this.asset,
    required this.unlocked,
  });

  factory _BadgeInfo.fromJson(Map<String, dynamic> json) {
    final key = _readString(json['key'], fallback: '');
    return _BadgeInfo(
      label: _readString(json['title'], fallback: 'Academy Badge'),
      asset: _badgeAsset(key),
      unlocked: json['unlocked'] == true,
    );
  }
}

class _CalendarEvent {
  final String date;
  final String time;
  final String country;
  final String event;
  final String impact;
  final String forecast;
  final String previous;

  const _CalendarEvent({
    required this.date,
    required this.time,
    required this.country,
    required this.event,
    required this.impact,
    required this.forecast,
    required this.previous,
  });

  factory _CalendarEvent.fromJson(Map<String, dynamic> json) {
    return _CalendarEvent(
      date: _readString(json['date'], fallback: 'Today'),
      time: _readString(json['time'], fallback: '--:--'),
      country: _readString(json['country'], fallback: 'US'),
      event: _readString(json['event'], fallback: 'Market Event'),
      impact: _readString(json['impact'], fallback: 'Medium'),
      forecast: _readString(json['forecast'], fallback: 'N/A'),
      previous: _readString(json['previous'], fallback: 'N/A'),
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

List<dynamic> _readNestedItems(dynamic responseData) {
  final data = _readDataMap(responseData);
  final items = data['items'];
  if (items is List) {
    return items;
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

int _readLessonsCount(dynamic lessons) {
  if (lessons is List) {
    return lessons.length;
  }
  return 0;
}

double _averageCourseProgress(List<_Course> courses) {
  if (courses.isEmpty) {
    return 0;
  }
  final total = courses.fold<double>(0, (sum, course) => sum + course.progress);
  return (total / courses.length) * 100;
}

String _rankAsset(int completedCourses) {
  if (completedCourses >= 3) {
    return 'assets/images/academy/ranks/Frame.png';
  }
  return 'assets/images/academy/ranks/Frame (1).png';
}

String _badgeAsset(String key) {
  return switch (key) {
    'beginner-complete' => 'assets/images/academy/badges/🎓.png',
    'knowledge-seeker' => 'assets/images/academy/badges/📚.png',
    'expert-trader' => 'assets/images/academy/badges/⭐.png',
    'master-trader' => 'assets/images/academy/badges/👑.png',
    _ => 'assets/images/academy/badges/⭐.png',
  };
}

Color _impactColor(String impact) {
  final normalized = impact.toLowerCase();
  if (normalized.contains('high')) {
    return const Color(0xFFe85b5b);
  }
  if (normalized.contains('low')) {
    return const Color(0xFF59c477);
  }
  return const Color(0xFFF6C63B);
}
