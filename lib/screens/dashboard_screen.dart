import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../providers/app_state.dart';
import '../models/research.dart';
import '../models/event.dart';
import '../models/announcement.dart';
import '../models/performance_metrics.dart';
import '../models/platform_activity.dart';
import '../services/performance_metrics_service.dart';
import '../services/platform_activity_service.dart';
import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 0;
  PerformanceMetrics? _performanceMetrics;
  bool _isLoadingMetrics = false;
  final PerformanceMetricsService _metricsService = PerformanceMetricsService();

  List<PlatformActivity> _platformActivity = [];
  bool _isLoadingActivity = false;
  final PlatformActivityService _activityService = PlatformActivityService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });

    // Initialize all data for dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().initializeApp();
      _loadPerformanceMetrics();
      _loadPlatformActivity();
    });
  }

  Future<void> _loadPerformanceMetrics() async {
    setState(() {
      _isLoadingMetrics = true;
    });

    try {
      final metrics = await _metricsService.getPerformanceMetrics();
      setState(() {
        _performanceMetrics = metrics;
        _isLoadingMetrics = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMetrics = false;
      });
      // Use default values on error
      _performanceMetrics = PerformanceMetrics(
        pageLoadTime: 1.2,
        uptime: 99.9,
      );
    }
  }

  Future<void> _loadPlatformActivity() async {
    setState(() {
      _isLoadingActivity = true;
    });

    try {
      final activity = await _activityService.getPlatformActivity(days: 7);
      setState(() {
        _platformActivity = activity;
        _isLoadingActivity = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingActivity = false;
      });
      // Use empty list on error
      _platformActivity = [];
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Text(
                      'Dashboard',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: -0.3, end: 0),
                    const SizedBox(height: 16),
                    Text(
                      'Overview of platform activity and insights',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimary
                                    .withOpacity(0.9),
                                fontWeight: FontWeight.w300,
                              ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 200.ms)
                        .slideY(begin: -0.2, end: 0),
                  ],
                ),
              ),
            ),

            // Dashboard Content
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Stats Row
                    _buildQuickStats(),
                    const SizedBox(height: 32),

                    // Charts and Analytics Row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 1000) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildActivityChart(),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: _buildRecentActivity(),
                              ),
                            ],
                          );
                        } else {
                          return Column(
                            children: [
                              _buildActivityChart(),
                              const SizedBox(height: 24),
                              _buildRecentActivity(),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 32),

                    // Content Overview
                    _buildContentOverview(),
                    const SizedBox(height: 32),

                    // Performance Metrics
                    _buildPerformanceMetrics(),
                  ],
                ),
              ),
            ),

            // Footer
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 800) {
              return Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Total Research',
                      '${appState.researchList.length}',
                      Icons.science,
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Upcoming Events',
                      '${appState.eventsList.length}',
                      Icons.event,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Announcements',
                      '${appState.announcementsList.length}',
                      Icons.campaign,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Team Members',
                      '${appState.teamMembers.length}',
                      Icons.people,
                      Colors.purple,
                    ),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Research',
                          '${appState.researchList.length}',
                          Icons.science,
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Upcoming Events',
                          '${appState.eventsList.length}',
                          Icons.event,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Announcements',
                          '${appState.announcementsList.length}',
                          Icons.campaign,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Team Members',
                          '${appState.teamMembers.length}',
                          Icons.people,
                          Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
          },
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.trending_up,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildActivityChart() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Platform Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 16),
            _isLoadingActivity
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : _buildActivityChartWidget(),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: 200.ms)
        .slideX(begin: -0.3, end: 0);
  }

  Widget _buildActivityChartWidget() {
    if (_platformActivity.isEmpty) {
      return Container(
        height: 240,
        child: Center(
          child: Text(
            'No activity data available',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ),
      );
    }

    return Container(
      height: 240,
      child: CustomPaint(
        painter: _ChartPainter(
          activityData: _platformActivity,
          textStyle: Theme.of(context).textTheme.bodySmall!,
          textColor: Theme.of(context).colorScheme.onSurface,
        ),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              'New research paper published',
              '2 hours ago',
              Icons.science,
              Theme.of(context).colorScheme.primary,
            ),
            _buildActivityItem(
              'Event registration opened',
              '4 hours ago',
              Icons.event,
              Colors.green,
            ),
            _buildActivityItem(
              'System maintenance completed',
              '1 day ago',
              Icons.build,
              Colors.orange,
            ),
            _buildActivityItem(
              'New team member joined',
              '2 days ago',
              Icons.person_add,
              Colors.purple,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: 400.ms)
        .slideX(begin: 0.3, end: 0);
  }

  Widget _buildActivityItem(
      String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentOverview() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Content Overview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 600) {
                      return Row(
                        children: [
                          Expanded(
                            child: _buildContentSection(
                              'Research Papers',
                              appState.researchList.length,
                              appState.featuredResearch.length,
                              Icons.science,
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildContentSection(
                              'Events',
                              appState.eventsList.length,
                              appState.upcomingEvents.length,
                              Icons.event,
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildContentSection(
                              'Announcements',
                              appState.announcementsList.length,
                              appState.featuredAnnouncements.length,
                              Icons.campaign,
                              Colors.orange,
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _buildContentSection(
                            'Research Papers',
                            appState.researchList.length,
                            appState.featuredResearch.length,
                            Icons.science,
                            Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          _buildContentSection(
                            'Events',
                            appState.eventsList.length,
                            appState.upcomingEvents.length,
                            Icons.event,
                            Colors.green,
                          ),
                          const SizedBox(height: 16),
                          _buildContentSection(
                            'Announcements',
                            appState.announcementsList.length,
                            appState.featuredAnnouncements.length,
                            Icons.campaign,
                            Colors.orange,
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 600.ms, delay: 600.ms)
            .slideY(begin: 0.3, end: 0);
      },
    );
  }

  Widget _buildContentSection(
      String title, int total, int featured, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$total Total',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          Text(
            '$featured Featured',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Metrics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 16),
            _isLoadingMetrics
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final metrics = _performanceMetrics ??
                          PerformanceMetrics(
                            pageLoadTime: 1.2,
                            uptime: 99.9,
                          );

                      if (constraints.maxWidth > 600) {
                        return Row(
                          children: [
                            Expanded(
                              child: _buildMetricItem(
                                  'Page Load Time',
                                  metrics.formattedPageLoadTime,
                                  Icons.speed,
                                  Colors.green),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricItem(
                                  'Uptime',
                                  metrics.formattedUptime,
                                  Icons.check_circle,
                                  Theme.of(context).colorScheme.primary),
                            ),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildMetricItem(
                                'Page Load Time',
                                metrics.formattedPageLoadTime,
                                Icons.speed,
                                Colors.green),
                            const SizedBox(height: 16),
                            _buildMetricItem(
                                'Uptime',
                                metrics.formattedUptime,
                                Icons.check_circle,
                                Theme.of(context).colorScheme.primary),
                          ],
                        );
                      }
                    },
                  ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: 800.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Widget _buildMetricItem(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<PlatformActivity> activityData;
  final TextStyle textStyle;
  final Color textColor;

  _ChartPainter({
    required this.activityData,
    required this.textStyle,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (activityData.isEmpty) return;

    // Reserve space for labels
    const chartTopPadding = 30.0; // Space for value labels
    const chartBottomPadding = 30.0; // Space for day labels
    const chartLeftPadding = 10.0;
    const chartRightPadding = 10.0;

    final chartWidth = size.width - chartLeftPadding - chartRightPadding;
    final chartHeight = size.height - chartTopPadding - chartBottomPadding;
    final chartTop = chartTopPadding;
    final chartLeft = chartLeftPadding;

    final paint = Paint()
      ..color = const Color(0xFF2E7D32) // Dark green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Find max activity for scaling
    final maxActivity = activityData
        .map((a) => a.activityCount)
        .reduce((a, b) => a > b ? a : b);

    // If maxActivity is 0, use 1 to avoid division by zero
    final scale = maxActivity > 0 ? maxActivity : 1.0;

    // Calculate points based on real data
    final points = <Offset>[];
    final dataLength = activityData.length;

    for (int i = 0; i < dataLength; i++) {
      final x = chartLeft + (chartWidth / (dataLength - 1)) * i;
      // Normalize activity count to 0-1 range, then scale to chart height
      // Invert Y so higher values are at the top
      final normalizedActivity = activityData[i].activityCount / scale;
      final y = chartTop +
          chartHeight *
              (1.0 - (normalizedActivity * 0.85 + 0.1)); // Leave margins
      points.add(Offset(x, y));
    }

    // Draw the line
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    // Draw points and labels
    final pointPaint = Paint()
      ..color = const Color(0xFF2E7D32) // Dark green
      ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: ui.TextDirection.ltr,
    );

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final activity = activityData[i];

      // Draw point
      canvas.drawCircle(point, 4, pointPaint);

      // Draw activity value above the point
      textPainter.text = TextSpan(
        text: '${activity.activityCount}',
        style: textStyle.copyWith(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          point.dx - textPainter.width / 2,
          point.dy - textPainter.height - 8,
        ),
      );

      // Draw day label below the chart
      final dayLabel =
          DateFormat('E').format(activity.date); // E = Mon, Tue, etc.
      textPainter.text = TextSpan(
        text: dayLabel,
        style: textStyle.copyWith(
          color: textColor.withOpacity(0.7),
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          point.dx - textPainter.width / 2,
          chartTop + chartHeight + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.activityData != activityData ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.textColor != textColor;
  }
}
