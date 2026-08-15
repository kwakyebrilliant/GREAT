import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'dart:html' as html;

import '../providers/app_state.dart';
import '../providers/auth_provider.dart';
import '../models/research.dart';
import '../models/event.dart';
import '../models/announcement.dart';
import '../models/event_registration.dart';
import '../models/performance_metrics.dart';
import '../models/platform_activity.dart';
import '../services/event_registration_service.dart';
import '../services/performance_metrics_service.dart';
import '../services/platform_activity_service.dart';
import '../models/research_content_type.dart';
import '../models/research_area.dart';
import '../services/newsletter_admin_service.dart';
import '../services/collaboration_admin_service.dart';
import '../utils/app_colors.dart';
import '../widgets/forms/research_form.dart';
import '../widgets/forms/event_form.dart';
import '../widgets/forms/announcement_form.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // Registration filter variables
  String _registrationSearchQuery = '';
  String _selectedEventFilter = 'All';
  String _selectedDateFilter = 'All';
  final TextEditingController _registrationSearchController =
      TextEditingController();

  // Registration data
  List<EventRegistration> _allRegistrations = [];
  bool _isLoadingRegistrations = false;
  final EventRegistrationService _registrationService =
      EventRegistrationService();

  // Performance metrics data
  PerformanceMetrics? _performanceMetrics;
  bool _isLoadingMetrics = false;
  final PerformanceMetricsService _metricsService = PerformanceMetricsService();

  // Platform activity data
  List<PlatformActivity> _platformActivity = [];
  bool _isLoadingActivity = false;
  final PlatformActivityService _activityService = PlatformActivityService();

  // Research management filters
  ResearchContentType? _researchContentTypeFilter;
  String? _researchAreaFilter;

  // Engagement data
  List<Map<String, dynamic>> _newsletterSubscribers = [];
  List<Map<String, dynamic>> _collaborationInquiries = [];
  bool _isLoadingEngagement = false;
  final NewsletterAdminService _newsletterAdminService =
      NewsletterAdminService();
  final CollaborationAdminService _collaborationAdminService =
      CollaborationAdminService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);

    // Update URL for web to /dashboard and save route
    if (kIsWeb) {
      html.window.history.pushState(null, '', '/dashboard');
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Save route in auth provider
      context.read<AuthProvider>().saveLastRoute('/dashboard');
      // Initialize all data for dashboard
      context.read<AppState>().initializeApp();
      _loadRegistrations();
      _loadPerformanceMetrics();
      _loadPlatformActivity();
      _loadEngagement();
    });
  }

  Future<void> _loadEngagement() async {
    setState(() => _isLoadingEngagement = true);
    try {
      final results = await Future.wait([
        _newsletterAdminService.getSubscribers(),
        _collaborationAdminService.getInquiries(),
      ]);
      if (!mounted) return;
      setState(() {
        _newsletterSubscribers = results[0];
        _collaborationInquiries = results[1];
        _isLoadingEngagement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingEngagement = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load engagement data: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  DateTime? _timestampFromDynamic(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  List<Research> _filterResearchList(List<Research> researchList) {
    return researchList.where((research) {
      if (_researchContentTypeFilter != null) {
        final type = ResearchContentType.fromFirestore(research.contentType);
        if (type != _researchContentTypeFilter) return false;
      }
      if (_researchAreaFilter != null &&
          research.category != _researchAreaFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  int _countByContentType(List<Research> researchList, ResearchContentType type) {
    return researchList
        .where((r) =>
            ResearchContentType.fromFirestore(r.contentType) == type)
        .length;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _registrationSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header with logout
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Admin Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const Spacer(),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    return PopupMenuButton<String>(
                      icon: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          authProvider.username
                                  ?.substring(0, 1)
                                  .toUpperCase() ??
                              'A',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onSelected: (value) async {
                        if (value == 'logout') {
                          await authProvider.logout();
                          if (context.mounted) {
                            // Update browser URL for web before navigation
                            if (kIsWeb) {
                              html.window.history.pushState(null, '', '/');
                            }
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              '/home',
                              (route) => false,
                            );
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'profile',
                          child: Row(
                            children: [
                              const Icon(Icons.person),
                              const SizedBox(width: 8),
                              Text('Welcome, ${authProvider.username}'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'logout',
                          child: Row(
                            children: [
                              Icon(Icons.logout),
                              SizedBox(width: 8),
                              Text('Logout'),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Tab Bar
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor:
                  Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              indicatorColor: Theme.of(context).colorScheme.primary,
              tabs: const [
                Tab(icon: Icon(Icons.dashboard), text: 'Overview'),
                Tab(icon: Icon(Icons.menu_book), text: 'Research & Knowledge'),
                Tab(icon: Icon(Icons.event), text: 'Events'),
                Tab(icon: Icon(Icons.campaign), text: 'Announcements'),
                Tab(icon: Icon(Icons.people), text: 'Registrations'),
                Tab(icon: Icon(Icons.mail_outline), text: 'Engagement'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildResearchManagementTab(),
                _buildEventsManagementTab(),
                _buildAnnouncementsManagementTab(),
                _buildRegistrationsManagementTab(),
                _buildEngagementManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats
            _buildQuickStats(),
            const SizedBox(height: 32),

            // Charts and Analytics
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
    );
  }

  Widget _buildResearchManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Research & Knowledge Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddResearchDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Research Output'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildResearchFilters(),
            const SizedBox(height: 24),
            _buildResearchList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Events Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddEventDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Event'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildEventsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementsManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Announcements Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddAnnouncementDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Announcement'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildAnnouncementsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationsManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Event Registrations',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                IconButton(
                  onPressed: _loadRegistrations,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh registrations',
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildRegistrationsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Engagement',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                IconButton(
                  onPressed: _loadEngagement,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh engagement data',
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isLoadingEngagement)
              const Center(child: CircularProgressIndicator())
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Newsletter Subscribers',
                      '${_newsletterSubscribers.length}',
                      Icons.mail_outline,
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Collaboration Requests',
                      '${_collaborationInquiries.length}',
                      Icons.handshake_outlined,
                      Colors.teal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Newsletter Subscribers',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildNewsletterSubscribersList(),
              const SizedBox(height: 32),
              Text(
                'Work With Us Requests',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildCollaborationInquiriesList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNewsletterSubscribersList() {
    if (_newsletterSubscribers.isEmpty) {
      return _buildEmptyEngagementCard('No newsletter subscribers yet.');
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _newsletterSubscribers.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final subscriber = _newsletterSubscribers[index];
          final email = subscriber['email'] as String? ?? 'Unknown email';
          final subscribedAt = _timestampFromDynamic(subscriber['subscribedAt']);
          final source = subscriber['source'] as String? ?? 'website';

          return ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(email),
            subtitle: Text(
              subscribedAt != null
                  ? 'Subscribed ${DateFormat('MMM d, yyyy').format(subscribedAt)} · $source'
                  : 'Source: $source',
            ),
          );
        },
      ),
    );
  }

  Widget _buildCollaborationInquiriesList() {
    if (_collaborationInquiries.isEmpty) {
      return _buildEmptyEngagementCard('No collaboration requests yet.');
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _collaborationInquiries.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final inquiry = _collaborationInquiries[index];
          final name = inquiry['name'] as String? ?? 'Unknown';
          final email = inquiry['email'] as String? ?? '';
          final organisation = inquiry['organisation'] as String? ?? '';
          final message = inquiry['message'] as String? ?? '';
          final status = inquiry['status'] as String? ?? 'new';
          final submittedAt = _timestampFromDynamic(inquiry['submittedAt']);

          return ExpansionTile(
            leading: const Icon(Icons.handshake_outlined),
            title: Text(name),
            subtitle: Text(
              submittedAt != null
                  ? '${DateFormat('MMM d, yyyy').format(submittedAt)} · $status'
                  : status,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (email.isNotEmpty)
                      Text('Email: $email',
                          style: Theme.of(context).textTheme.bodyMedium),
                    if (organisation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Organisation: $organisation',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.8),
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyEngagementCard(String message) {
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
        child: Center(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ),
      ),
    );
  }

  // Overview Tab Widgets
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
                      'Research Outputs',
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
                      'Total Registrations',
                      '${_getTotalRegistrations()}',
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
                          'Research Outputs',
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
                          'Total Registrations',
                          '${_getTotalRegistrations()}',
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
    return Consumer<AppState>(
      builder: (context, appState, child) {
        // Collect all activities
        final activities = <_ActivityItem>[];

        // Helper function to parse date string
        DateTime? _parseDate(String? dateString) {
          if (dateString == null || dateString.isEmpty) return null;
          try {
            return DateTime.parse(dateString);
          } catch (e) {
            // Try parsing common date formats
            try {
              if (dateString.contains('T')) {
                return DateTime.parse(dateString);
              }
              if (dateString.contains('-') && dateString.length >= 10) {
                return DateTime.parse(dateString.substring(0, 10));
              }
            } catch (_) {}
            return null;
          }
        }

        final now = DateTime.now();
        final thirtyDaysAgo = now.subtract(const Duration(days: 30));
        final sixtyDaysAgo = now.subtract(const Duration(days: 60));

        // Get recent research papers (published in last 60 days, sorted by publication date)
        final recentResearch = appState.researchList.where((r) {
          if (r.publicationDate.isEmpty) return false;
          final pubDate = _parseDate(r.publicationDate);
          if (pubDate == null) return false;
          // Show research published in the last 60 days and not in the future
          return pubDate.isAfter(sixtyDaysAgo) && pubDate.isBefore(now.add(const Duration(days: 1)));
        }).toList();

        recentResearch.sort((a, b) {
          final dateA = _parseDate(a.publicationDate);
          final dateB = _parseDate(b.publicationDate);
          if (dateA == null && dateB == null) return 0;
          if (dateA == null) return 1;
          if (dateB == null) return -1;
          return dateB.compareTo(dateA);
        });

        for (var research in recentResearch.take(5)) {
          final pubDate = _parseDate(research.publicationDate);
          if (pubDate != null) {
            final contentType =
                ResearchContentType.fromFirestore(research.contentType);
            activities.add(_ActivityItem(
              title: 'New ${contentType.label} added',
              description: research.title,
              timestamp: pubDate,
              icon: Icons.science,
              color: Theme.of(context).colorScheme.primary,
            ));
          }
        }

        // Get recent events - use createdAt if available, otherwise fall back to startDate for upcoming events
        final recentEvents = appState.eventsList.where((e) {
          // If createdAt is available, use it to filter
          if (e.createdAt != null) {
            return e.createdAt!.isAfter(sixtyDaysAgo);
          }
          // Otherwise, show upcoming events (they were likely added recently) or events that started in the last 7 days
          final sevenDaysAgo = now.subtract(const Duration(days: 7));
          return e.startDate.isAfter(sevenDaysAgo);
        }).toList()
          ..sort((a, b) {
            // Sort by createdAt if available, otherwise by startDate
            if (a.createdAt != null && b.createdAt != null) {
              return b.createdAt!.compareTo(a.createdAt!);
            }
            if (a.createdAt != null) return -1;
            if (b.createdAt != null) return 1;
            return b.startDate.compareTo(a.startDate);
          });

        for (var event in recentEvents.take(5)) {
          // Use createdAt if available, otherwise use startDate for upcoming events or current time as proxy
          final activityTime = event.createdAt ?? 
              (event.startDate.isAfter(now) 
                  ? now.subtract(const Duration(hours: 1))
                  : event.startDate);
          
          activities.add(_ActivityItem(
            title: 'New event added',
            description: event.title,
            timestamp: activityTime,
            icon: Icons.event,
            color: Colors.green,
          ));
        }

        // Get recent announcements - use createdAt if available, otherwise use publishDate
        final recentAnnouncements = appState.announcementsList.where((a) {
          // Use createdAt if available, otherwise use publishDate
          final activityDate = a.createdAt ?? a.publishDate;
          // Only show announcements from the last 60 days and not expired
          return !a.isExpired &&
              activityDate.isAfter(sixtyDaysAgo) &&
              activityDate.isBefore(now.add(const Duration(days: 1)));
        }).toList()
          ..sort((a, b) {
            // Sort by createdAt if available, otherwise by publishDate
            final dateA = a.createdAt ?? a.publishDate;
            final dateB = b.createdAt ?? b.publishDate;
            return dateB.compareTo(dateA);
          });

        for (var announcement in recentAnnouncements.take(5)) {
          // Use createdAt if available, otherwise use publishDate
          final activityTime = announcement.createdAt ?? announcement.publishDate;
          activities.add(_ActivityItem(
            title: 'New announcement added',
            description: announcement.title,
            timestamp: activityTime,
            icon: Icons.campaign,
            color: Colors.orange,
          ));
        }

        // Get recent registrations (last 30 days)
        final recentRegistrations = _allRegistrations
            .where((r) => r.registeredAt.isAfter(thirtyDaysAgo))
            .toList()
          ..sort((a, b) => b.registeredAt.compareTo(a.registeredAt));

        for (var registration in recentRegistrations.take(5)) {
          activities.add(_ActivityItem(
            title: 'New event registration',
            description:
                '${registration.name} registered for ${registration.eventTitle}',
            timestamp: registration.registeredAt,
            icon: Icons.person_add,
            color: Colors.purple,
          ));
        }

        // Sort all activities by timestamp (most recent first) and take top 5
        activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        final recentActivities = activities.take(5).toList();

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
                if (recentActivities.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Text(
                        'No recent activity',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                      ),
                    ),
                  )
                else
                  ...recentActivities.map((activity) {
                    String displayTitle;
                    if (activity.description.isNotEmpty) {
                      // Truncate long descriptions
                      final truncatedDesc = activity.description.length > 40
                          ? '${activity.description.substring(0, 40)}...'
                          : activity.description;
                      displayTitle = '${activity.title}: $truncatedDesc';
                    } else {
                      displayTitle = activity.title;
                    }
                    return _buildActivityItem(
                      displayTitle,
                      activity.timeAgo,
                      activity.icon,
                      activity.color,
                    );
                  }),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 600.ms, delay: 400.ms)
            .slideX(begin: 0.3, end: 0);
      },
    );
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
                            child: _buildResearchKnowledgeOverview(appState),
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
                          _buildResearchKnowledgeOverview(appState),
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

  // Management Tab Widgets
  Widget _buildResearchFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filter by knowledge type',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All types'),
              selected: _researchContentTypeFilter == null,
              onSelected: (_) {
                setState(() => _researchContentTypeFilter = null);
              },
            ),
            ...ResearchContentType.values.map(
              (type) => FilterChip(
                label: Text(type.label),
                selected: _researchContentTypeFilter == type,
                onSelected: (selected) {
                  setState(() {
                    _researchContentTypeFilter = selected ? type : null;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Filter by research area',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All areas'),
              selected: _researchAreaFilter == null,
              onSelected: (_) {
                setState(() => _researchAreaFilter = null);
              },
            ),
            ...researchAreaTitles.map(
              (area) => FilterChip(
                label: Text(area),
                selected: _researchAreaFilter == area,
                onSelected: (selected) {
                  setState(() {
                    _researchAreaFilter = selected ? area : null;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResearchKnowledgeOverview(AppState appState) {
    final primary = Theme.of(context).colorScheme.primary;
    final researchList = appState.researchList;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book, color: primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Research & Knowledge',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${researchList.length} Total',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          Text(
            '${appState.featuredResearch.length} Featured',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ResearchContentType.values.map((type) {
              final count = _countByContentType(researchList, type);
              return Chip(
                label: Text('${type.label}: $count'),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResearchList() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final filteredResearch = _filterResearchList(appState.researchList);

        if (filteredResearch.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                appState.researchList.isEmpty
                    ? 'No research outputs yet. Add your first output to get started.'
                    : 'No research outputs match the selected filters.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 1;
            if (constraints.maxWidth > 1200) {
              crossAxisCount = 3;
            } else if (constraints.maxWidth > 800) {
              crossAxisCount = 2;
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              itemCount: filteredResearch.length,
              itemBuilder: (context, index) {
                final research = filteredResearch[index];
                return _buildResearchCard(research);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildResearchCard(Research research) {
    final contentType = ResearchContentType.fromFirestore(research.contentType);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.science,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    research.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditResearchDialog(research);
                    } else if (value == 'delete') {
                      _showDeleteResearchDialog(research);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Chip(
                  label: Text(
                    contentType.label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
                if (research.category.isNotEmpty)
                  Chip(
                    label: Text(
                      research.category,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              research.abstract,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            if (research.publicationDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      research.publicationDate,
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
            if (research.journal.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        research.journal,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Icon(
                  Icons.person,
                  size: 16,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    research.authors.isNotEmpty
                        ? research.authors.first
                        : 'Unknown Author',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 1;
            if (constraints.maxWidth > 1200) {
              crossAxisCount = 3;
            } else if (constraints.maxWidth > 800) {
              crossAxisCount = 2;
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: appState.eventsList.length,
              itemBuilder: (context, index) {
                final event = appState.eventsList[index];
                return _buildEventCard(event);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEventCard(Event event) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    event.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditEventDialog(event);
                    } else if (value == 'delete') {
                      _showDeleteEventDialog(event);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    DateFormat('MMM dd, yyyy').format(event.startDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementsList() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 1;
            if (constraints.maxWidth > 1200) {
              crossAxisCount = 3;
            } else if (constraints.maxWidth > 800) {
              crossAxisCount = 2;
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: appState.announcementsList.length,
              itemBuilder: (context, index) {
                final announcement = appState.announcementsList[index];
                return _buildAnnouncementCard(announcement);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.campaign,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    announcement.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditAnnouncementDialog(announcement);
                    } else if (value == 'delete') {
                      _showDeleteAnnouncementDialog(announcement);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              announcement.content,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.person,
                  size: 16,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    announcement.author,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadRegistrations() async {
    setState(() {
      _isLoadingRegistrations = true;
    });

    try {
      // Get all registrations from Firebase
      final allRegs = await _registrationService.getAllRegistrations();

      setState(() {
        _allRegistrations = allRegs;
        _isLoadingRegistrations = false;
      });
    } catch (e) {
      debugPrint('Error loading registrations: $e');
      setState(() {
        _isLoadingRegistrations = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load registrations: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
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
      debugPrint('Error loading performance metrics: $e');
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
      debugPrint('Error loading platform activity: $e');
      setState(() {
        _isLoadingActivity = false;
      });
      // Use empty list on error
      _platformActivity = [];
    }
  }

  Widget _buildRegistrationsList() {
    if (_isLoadingRegistrations) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(48.0),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_allRegistrations.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(48.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.people_outline,
                  size: 64,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No registrations yet',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Event registrations will appear here once users register',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Filter registrations based on search and filters
    List<EventRegistration> filteredRegistrations =
        _allRegistrations.where((registration) {
      // Search filter
      if (_registrationSearchQuery.isNotEmpty) {
        final query = _registrationSearchQuery.toLowerCase();
        if (!registration.name.toLowerCase().contains(query) &&
            !registration.email.toLowerCase().contains(query) &&
            !registration.eventTitle.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Event filter
      if (_selectedEventFilter != 'All' &&
          registration.eventTitle != _selectedEventFilter) {
        return false;
      }

      // Date filter
      if (_selectedDateFilter != 'All') {
        final registrationDate = registration.registeredAt;
        final now = DateTime.now();

        switch (_selectedDateFilter) {
          case 'Today':
            if (!_isSameDay(registrationDate, now)) return false;
            break;
          case 'This Week':
            final weekStart = now.subtract(Duration(days: now.weekday - 1));
            if (registrationDate.isBefore(weekStart) ||
                registrationDate.isAfter(now.add(Duration(days: 7))))
              return false;
            break;
          case 'This Month':
            if (registrationDate.year != now.year ||
                registrationDate.month != now.month) return false;
            break;
          case 'Last 7 Days':
            final weekAgo = now.subtract(Duration(days: 7));
            if (registrationDate.isBefore(weekAgo)) return false;
            break;
        }
      }

      return true;
    }).toList();

    // Get unique events for filter dropdown
    final uniqueEvents =
        _allRegistrations.map((r) => r.eventTitle).toSet().toList()..sort();
    uniqueEvents.insert(0, 'All');

    final registrations = filteredRegistrations;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Event Registrations',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '${registrations.length} Total',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Filter Controls
                Row(
                  children: [
                    // Search Input
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _registrationSearchController,
                        decoration: InputDecoration(
                          hintText: 'Search by name, email, or event...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _registrationSearchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _registrationSearchController.clear();
                                    setState(() {
                                      _registrationSearchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _registrationSearchQuery = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Event Filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedEventFilter,
                        decoration: InputDecoration(
                          labelText: 'Event',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: uniqueEvents.map((String event) {
                          return DropdownMenuItem<String>(
                            value: event,
                            child: Text(
                              event,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedEventFilter = newValue!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Date Filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedDateFilter,
                        decoration: InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [
                          'All',
                          'Today',
                          'This Week',
                          'This Month',
                          'Last 7 Days',
                        ].map((String date) {
                          return DropdownMenuItem<String>(
                            value: date,
                            child: Text(date),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedDateFilter = newValue!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            ),
            child: Row(
              children: [
                SizedBox(width: 40), // Space for avatar
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Text(
                    'User',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Event',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Date',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: registrations.length,
            itemBuilder: (context, index) {
              final registration = registrations[index];
              final isEven = index % 2 == 0;

              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isEven
                      ? Theme.of(context).colorScheme.surface
                      : Theme.of(context)
                          .colorScheme
                          .surfaceVariant
                          .withOpacity(0.1),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: Theme.of(context).colorScheme.primary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            registration.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            registration.email,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.7),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        registration.eventTitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: Text(
                        DateFormat('MMM dd, yyyy')
                            .format(registration.registeredAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper methods
  int _getTotalRegistrations() {
    return _allRegistrations.length;
  }

  // Dialog methods
  void _showAddResearchDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: ResearchForm(
            onSubmit: (research) async {
              try {
                // Add research to Firebase and state
                await context.read<AppState>().addResearch(research);

                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Research "${research.title}" added successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add research: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }

  void _showAddEventDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: EventForm(
            onSubmit: (event) async {
              try {
                // Add event to Firebase first
                await context.read<AppState>().addEvent(event);

                // Close dialog only after successful addition
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Event "${event.title}" added successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add event: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
                // Don't rethrow - keep dialog open so user can fix errors
              }
            },
          ),
        ),
      ),
    );
  }

  void _showAddAnnouncementDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: AnnouncementForm(
            onSubmit: (announcement) async {
              try {
                // Add announcement to Firebase and state
                await context.read<AppState>().addAnnouncement(announcement);

                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Announcement "${announcement.title}" added successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add announcement: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }

  void _showEditResearchDialog(Research research) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: ResearchForm(
            research: research,
            onSubmit: (updatedResearch) async {
              try {
                // Update research in Firebase and state
                await context.read<AppState>().updateResearch(updatedResearch);

                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Research "${updatedResearch.title}" updated successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update research: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }

  void _showEditEventDialog(Event event) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: EventForm(
            event: event,
            onSubmit: (updatedEvent) async {
              try {
                // Update event in Firebase first
                await context.read<AppState>().updateEvent(updatedEvent);

                // Close dialog only after successful update
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Event "${updatedEvent.title}" updated successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update event: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
                // Don't rethrow - keep dialog open so user can fix errors
              }
            },
          ),
        ),
      ),
    );
  }

  void _showEditAnnouncementDialog(Announcement announcement) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.9,
          child: AnnouncementForm(
            announcement: announcement,
            onSubmit: (updatedAnnouncement) async {
              try {
                // Update announcement in Firebase and state
                await context
                    .read<AppState>()
                    .updateAnnouncement(updatedAnnouncement);

                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Announcement "${updatedAnnouncement.title}" updated successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update announcement: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }

  void _showDeleteResearchDialog(Research research) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Research Output'),
        content: Text('Are you sure you want to delete "${research.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await context.read<AppState>().deleteResearch(research.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Research "${research.title}" deleted successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete research: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showDeleteEventDialog(Event event) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Are you sure you want to delete "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await context.read<AppState>().deleteEvent(event.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Event "${event.title}" deleted successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete event: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAnnouncementDialog(Announcement announcement) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Announcement'),
        content:
            Text('Are you sure you want to delete "${announcement.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await context
                    .read<AppState>()
                    .deleteAnnouncement(announcement.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Announcement "${announcement.title}" deleted successfully'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete announcement: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Helper method to check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}

// Helper class for activity items
class _ActivityItem {
  final String title;
  final String description;
  final DateTime timestamp;
  final IconData icon;
  final Color color;

  _ActivityItem({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.color,
  });

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    // Handle future dates (shouldn't happen, but just in case)
    if (difference.isNegative) {
      final futureDiff = timestamp.difference(now);
      if (futureDiff.inDays > 0) {
        return 'In ${futureDiff.inDays} ${futureDiff.inDays == 1 ? 'day' : 'days'}';
      } else if (futureDiff.inHours > 0) {
        return 'In ${futureDiff.inHours} ${futureDiff.inHours == 1 ? 'hour' : 'hours'}';
      } else {
        return 'Soon';
      }
    }

    // Handle past dates
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inSeconds > 10) {
      return '${difference.inSeconds} seconds ago';
    } else {
      return 'Just now';
    }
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
      ..color = AppColors.primary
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
      ..color = AppColors.primary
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
