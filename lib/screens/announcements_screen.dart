import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../models/announcement.dart';
import '../utils/app_colors.dart';
import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  AnnouncementType? _selectedFilter;
  AnnouncementPriority? _selectedPriority;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Initialize announcements data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Announcement Statistics Section (Header)
            LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth > 600 ? 24 : 16,
                    vertical: constraints.maxWidth > 600 ? 80 : 60,
                  ),
                  decoration:
                      const BoxDecoration(gradient: AppColors.heroGradient),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Consumer<AppState>(
                        builder: (context, appState, child) {
                          final totalAnnouncements =
                              appState.announcementsList.length;
                          final pinnedAnnouncements = appState.announcementsList
                              .where((a) => a.isPinned)
                              .length;
                          final totalViews =
                              appState.announcementsList.fold<int>(
                            0,
                            (sum, announcement) => sum + announcement.viewCount,
                          );

                          return _AnnouncementStatistics(
                            totalAnnouncements: totalAnnouncements,
                            pinnedAnnouncements: pinnedAnnouncements,
                            totalViews: totalViews,
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),

            // Content Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search and Filter Section
                    _buildSearchAndFilter(),
                    const SizedBox(height: 32),

                    // Announcements List
                    Consumer<AppState>(
                      builder: (context, appState, child) {
                        if (appState.isLoadingAnnouncements) {
                          return const _AnnouncementsLoadingGrid();
                        }

                        if (appState.announcementsList.isEmpty) {
                          return const _EmptyAnnouncementsState();
                        }

                        final filteredAnnouncements = _getFilteredAnnouncements(
                            appState.announcementsList);
                        return _AnnouncementsList(
                            announcements: filteredAnnouncements);
                      },
                    ),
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

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search announcements...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Filter Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Type Filter
              FilterChip(
                label: const Text('All Types'),
                selected: _selectedFilter == null,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = selected ? null : _selectedFilter;
                  });
                },
              ),
              ...AnnouncementType.values
                  .where((type) => type != AnnouncementType.policy)
                  .map((type) {
                return FilterChip(
                  label: Text(type.displayName),
                  selected: _selectedFilter == type,
                  onSelected: (selected) {
                    setState(() {
                      _selectedFilter = selected ? type : null;
                    });
                  },
                );
              }),

              const SizedBox(width: 16),

              // Priority Filter
              FilterChip(
                label: const Text('All Priorities'),
                selected: _selectedPriority == null,
                onSelected: (selected) {
                  setState(() {
                    _selectedPriority = selected ? null : _selectedPriority;
                  });
                },
              ),
              ...AnnouncementPriority.values.map((priority) {
                return FilterChip(
                  label: Text(priority.displayName),
                  selected: _selectedPriority == priority,
                  onSelected: (selected) {
                    setState(() {
                      _selectedPriority = selected ? priority : null;
                    });
                  },
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  List<Announcement> _getFilteredAnnouncements(
      List<Announcement> announcements) {
    return announcements.where((announcement) {
      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!announcement.title.toLowerCase().contains(query) &&
            !announcement.content.toLowerCase().contains(query) &&
            !announcement.author.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Filter by type
      if (_selectedFilter != null && announcement.type != _selectedFilter) {
        return false;
      }

      // Filter by priority
      if (_selectedPriority != null &&
          announcement.priority != _selectedPriority) {
        return false;
      }

      // Filter out expired announcements
      if (announcement.isExpired) {
        return false;
      }

      return true;
    }).toList()
      ..sort((a, b) {
        // Sort by pinned first, then by priority, then by date
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;

        if (a.priority != b.priority) {
          return b.priority.index.compareTo(a.priority.index);
        }

        return b.publishDate.compareTo(a.publishDate);
      });
  }
}

class _AnnouncementStatistics extends StatelessWidget {
  final int totalAnnouncements;
  final int pinnedAnnouncements;
  final int totalViews;

  const _AnnouncementStatistics({
    required this.totalAnnouncements,
    required this.pinnedAnnouncements,
    required this.totalViews,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 800;
        final bool isTablet = constraints.maxWidth > 600;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isDesktop
              ? 32
              : isTablet
                  ? 24
                  : 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Announcements Overview',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: isDesktop
                          ? 48
                          : isTablet
                              ? 36
                              : 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isDesktop ? 8 : 4),
              Text(
                'Stay updated with the latest news and updates',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: isDesktop
                          ? 24
                          : isTablet
                              ? 20
                              : 16,
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimary
                          .withOpacity(0.9),
                      fontWeight: FontWeight.w300,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                  height: isDesktop
                      ? 32
                      : isTablet
                          ? 24
                          : 16),
              if (isDesktop)
                // Desktop layout - horizontal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(
                      context,
                      'Total Announcements',
                      totalAnnouncements.toString(),
                      Icons.campaign,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: true,
                      isTablet: false,
                    ),
                    _buildStatItem(
                      context,
                      'Pinned Announcements',
                      pinnedAnnouncements.toString(),
                      Icons.push_pin,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: true,
                      isTablet: false,
                    ),
                    _buildStatItem(
                      context,
                      'Total Views',
                      totalViews.toString(),
                      Icons.visibility,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: true,
                      isTablet: false,
                    ),
                  ],
                )
              else
                // Mobile/Tablet layout - vertical
                Column(
                  children: [
                    _buildStatItem(
                      context,
                      'Total Announcements',
                      totalAnnouncements.toString(),
                      Icons.campaign,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: false,
                      isTablet: isTablet,
                    ),
                    SizedBox(height: isTablet ? 24 : 16),
                    _buildStatItem(
                      context,
                      'Pinned Announcements',
                      pinnedAnnouncements.toString(),
                      Icons.push_pin,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: false,
                      isTablet: isTablet,
                    ),
                    SizedBox(height: isTablet ? 24 : 16),
                    _buildStatItem(
                      context,
                      'Total Views',
                      totalViews.toString(),
                      Icons.visibility,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: false,
                      isTablet: isTablet,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildStatItem(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, {
    required bool isDesktop,
    required bool isTablet,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(isDesktop
              ? 20
              : isTablet
                  ? 16
                  : 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: isDesktop
                ? 40
                : isTablet
                    ? 32
                    : 28,
            color: color,
          ),
        ),
        SizedBox(
            height: isDesktop
                ? 16
                : isTablet
                    ? 12
                    : 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: isDesktop
                    ? 48
                    : isTablet
                        ? 36
                        : 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        SizedBox(height: isDesktop ? 8 : 4),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: isDesktop
                    ? 18
                    : isTablet
                        ? 16
                        : 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _AnnouncementsList extends StatelessWidget {
  final List<Announcement> announcements;

  const _AnnouncementsList({required this.announcements});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: announcements.map((announcement) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _AnnouncementCard(announcement: announcement),
        );
      }).toList(),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;

  const _AnnouncementCard({required this.announcement});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: InkWell(
        onTap: () => _showAnnouncementDetails(context, announcement),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Type and Priority Badges
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(announcement.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      announcement.type.displayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getTypeColor(announcement.type),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(announcement.priority)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      announcement.priority.displayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getPriorityColor(announcement.priority),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const Spacer(),
                  if (announcement.isPinned)
                    Icon(
                      Icons.push_pin,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    announcement.formattedPublishDate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                announcement.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Content Preview
              Text(
                announcement.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Footer Row
              Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 16,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    announcement.author,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.visibility,
                    size: 16,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${announcement.viewCount}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Color _getTypeColor(AnnouncementType type) {
    switch (type) {
      case AnnouncementType.general:
        return AppColors.primary;
      case AnnouncementType.event:
        return Colors.green;
      case AnnouncementType.research:
        return Colors.purple;
      case AnnouncementType.maintenance:
        return Colors.orange;
      case AnnouncementType.policy:
        return Colors.indigo;
      case AnnouncementType.urgent:
        return Colors.red;
    }
  }

  Color _getPriorityColor(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.low:
        return Colors.grey;
      case AnnouncementPriority.normal:
        return AppColors.primary;
      case AnnouncementPriority.high:
        return Colors.orange;
      case AnnouncementPriority.urgent:
        return Colors.red;
    }
  }

  void _showAnnouncementDetails(
      BuildContext context, Announcement announcement) {
    // Increment view count when announcement is viewed
    context.read<AppState>().incrementAnnouncementViewCount(announcement.id);

    showDialog<void>(
      context: context,
      builder: (context) => Consumer<AppState>(
        builder: (context, appState, child) {
          // Get the updated announcement from state if available
          final updatedAnnouncement = appState.announcementsList.firstWhere(
            (a) => a.id == announcement.id,
            orElse: () => announcement,
          );

          return AlertDialog(
            title: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTypeColor(updatedAnnouncement.type)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    updatedAnnouncement.type.displayName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getTypeColor(updatedAnnouncement.type),
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                if (updatedAnnouncement.isPinned)
                  Icon(
                    Icons.push_pin,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    updatedAnnouncement.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'By ${updatedAnnouncement.author} • ${updatedAnnouncement.formattedPublishDate}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.visibility,
                        size: 16,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${updatedAnnouncement.viewCount}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    updatedAnnouncement.content,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AnnouncementsLoadingGrid extends StatelessWidget {
  const _AnnouncementsLoadingGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Card(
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
                        height: 20,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 16,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 24,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 16,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _EmptyAnnouncementsState extends StatelessWidget {
  const _EmptyAnnouncementsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Icon(
            Icons.campaign,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No announcements available',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new announcements.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
          ),
        ],
      ),
    );
  }
}
