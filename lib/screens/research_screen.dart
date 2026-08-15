import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/app_state.dart';
import '../utils/app_colors.dart';
import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';
import '../models/research.dart';
import '../models/research_content_type.dart';
import '../models/research_area.dart';
import '../services/doi_metrics_service.dart';

class ResearchScreen extends StatefulWidget {
  const ResearchScreen({super.key});

  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  final Set<ResearchContentType> _selectedContentTypes = {};
  final Set<String> _selectedResearchAreas = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadResearch();
    });
  }

  List<Research> _filterResearch(List<Research> items) {
    return items.where((item) {
      final type = ResearchContentType.fromFirestore(item.contentType);
      final typeMatch =
          _selectedContentTypes.isEmpty || _selectedContentTypes.contains(type);
      final areaMatch = _selectedResearchAreas.isEmpty ||
          _selectedResearchAreas.contains(item.category);
      return typeMatch && areaMatch;
    }).toList();
  }

  void _toggleContentType(ResearchContentType type) {
    setState(() {
      if (_selectedContentTypes.contains(type)) {
        _selectedContentTypes.remove(type);
      } else {
        _selectedContentTypes.add(type);
      }
    });
  }

  void _toggleResearchArea(String area) {
    setState(() {
      if (_selectedResearchAreas.contains(area)) {
        _selectedResearchAreas.remove(area);
      } else {
        _selectedResearchAreas.add(area);
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedContentTypes.clear();
      _selectedResearchAreas.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasFilters =
        _selectedContentTypes.isNotEmpty || _selectedResearchAreas.isNotEmpty;
    final selectedAreaDetails = _selectedResearchAreas.length == 1
        ? researchAreaByTitle(_selectedResearchAreas.first)
        : null;

    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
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
                      child: Column(
                        children: [
                          Text(
                            'Research',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Browse knowledge outputs and explore work across our research areas.',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                            textAlign: TextAlign.center,
                          ),
                          if (!hasFilters) ...[
                            const SizedBox(height: 32),
                            Consumer<AppState>(
                              builder: (context, appState, child) {
                                return _ResearchStatistics(
                                  researchList: appState.researchList,
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 80),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Research & Knowledge',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ResearchContentType.values.map((type) {
                        final selected =
                            _selectedContentTypes.contains(type);
                        return FilterChip(
                          label: Text(type.label),
                          selected: selected,
                          onSelected: (_) => _toggleContentType(type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Research Areas',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: researchAreas.map((area) {
                        final selected =
                            _selectedResearchAreas.contains(area.title);
                        return FilterChip(
                          label: Text(area.title),
                          selected: selected,
                          onSelected: (_) => _toggleResearchArea(area.title),
                        );
                      }).toList(),
                    ),
                    if (selectedAreaDetails != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primaryContainer
                              .withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              selectedAreaDetails.icon,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                selectedAreaDetails.description,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (hasFilters) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear_all),
                          label: const Text('Clear filters'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    Consumer<AppState>(
                      builder: (context, appState, child) {
                        if (appState.isLoadingResearch) {
                          return const _ResearchLoadingGrid();
                        }

                        final filteredResearch =
                            _filterResearch(appState.researchList);

                        if (filteredResearch.isEmpty) {
                          return _EmptyResearchState(
                            hasFilters: hasFilters,
                          );
                        }

                        return _ResearchGrid(research: filteredResearch);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class _ResearchStatistics extends StatefulWidget {
  final List<Research> researchList;

  const _ResearchStatistics({
    required this.researchList,
  });

  @override
  State<_ResearchStatistics> createState() => _ResearchStatisticsState();
}

class _ResearchStatisticsState extends State<_ResearchStatistics> {
  final DoiMetricsService _metricsService = DoiMetricsService();
  int _totalDownloads = 0;
  int _totalCitations = 0;
  bool _isLoadingMetrics = true;

  @override
  void initState() {
    super.initState();
    _loadAggregatedMetrics();
  }

  Future<void> _loadAggregatedMetrics() async {
    if (widget.researchList.isEmpty) {
      setState(() {
        _isLoadingMetrics = false;
      });
      return;
    }

    int totalDownloads = 0;
    int totalCitations = 0;

    // Filter research items with DOIs
    final researchWithDois = widget.researchList
        .where((research) => research.doi.isNotEmpty)
        .toList();

    if (researchWithDois.isEmpty) {
      setState(() {
        _isLoadingMetrics = false;
      });
      return;
    }

    // Fetch metrics for all research items in parallel
    final futures = researchWithDois.map((research) async {
      try {
        return await _metricsService.getMetrics(research.doi);
      } catch (e) {
        // Return zeros if this item fails
        return {'downloads': 0, 'citations': 0};
      }
    }).toList();

    // Wait for all requests to complete
    final results = await Future.wait(futures);

    // Sum up all the metrics
    for (var metrics in results) {
      totalDownloads += metrics['downloads'] ?? 0;
      totalCitations += metrics['citations'] ?? 0;
    }

    setState(() {
      _totalDownloads = totalDownloads;
      _totalCitations = totalCitations;
      _isLoadingMetrics = false;
    });
  }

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
                'Research Publications Overview',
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
                'Comprehensive statistics of our research output',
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
                      'Total Publications',
                      widget.researchList.length.toString(),
                      Icons.library_books,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: true,
                      isTablet: false,
                    ),
                    _buildStatItem(
                      context,
                      'Total Downloads',
                      _isLoadingMetrics ? '...' : _totalDownloads.toString(),
                      Icons.download,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: true,
                      isTablet: false,
                    ),
                    _buildStatItem(
                      context,
                      'Total Citations',
                      _isLoadingMetrics ? '...' : _totalCitations.toString(),
                      Icons.format_quote,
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
                      'Total Publications',
                      widget.researchList.length.toString(),
                      Icons.library_books,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: false,
                      isTablet: isTablet,
                    ),
                    SizedBox(height: isTablet ? 24 : 16),
                    _buildStatItem(
                      context,
                      'Total Downloads',
                      _isLoadingMetrics ? '...' : _totalDownloads.toString(),
                      Icons.download,
                      Theme.of(context).colorScheme.onPrimary,
                      isDesktop: false,
                      isTablet: isTablet,
                    ),
                    SizedBox(height: isTablet ? 24 : 16),
                    _buildStatItem(
                      context,
                      'Total Citations',
                      _isLoadingMetrics ? '...' : _totalCitations.toString(),
                      Icons.format_quote,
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

class _ResearchGrid extends StatelessWidget {
  final List<Research> research;

  const _ResearchGrid({required this.research});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Always show 3 columns when there's enough space, otherwise responsive
        int crossAxisCount;
        double childAspectRatio;

        if (constraints.maxWidth > 800) {
          // Desktop/Tablet: Always 3 columns
          crossAxisCount = 3;
          childAspectRatio = 0.85;
        } else {
          // Mobile: Single column
          crossAxisCount = 1;
          childAspectRatio = 1.4;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
          ),
          itemCount: research.length,
          itemBuilder: (context, index) {
            final item = research[index];
            return _ResearchCard(research: item);
          },
        );
      },
    );
  }
}

class _ResearchDetailsDialog extends StatefulWidget {
  final Research research;

  const _ResearchDetailsDialog({required this.research});

  @override
  State<_ResearchDetailsDialog> createState() => _ResearchDetailsDialogState();
}

class _ResearchDetailsDialogState extends State<_ResearchDetailsDialog> {
  final DoiMetricsService _metricsService = DoiMetricsService();
  int? _citationCount;
  int? _downloadCount;
  bool _isLoadingMetrics = true;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    if (widget.research.doi.isEmpty) {
      setState(() {
        _isLoadingMetrics = false;
        _citationCount = 0;
        _downloadCount = 0;
      });
      return;
    }

    try {
      final metrics = await _metricsService.getMetrics(widget.research.doi);
      setState(() {
        _citationCount = metrics['citations'];
        _downloadCount = metrics['downloads'];
        _isLoadingMetrics = false;
      });
    } catch (e) {
      setState(() {
        _citationCount = 0;
        _downloadCount = 0;
        _isLoadingMetrics = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.research.title,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.research.category,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const SizedBox(height: 16),

              // Authors
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Authors: ${widget.research.authors.join(', ')}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Publication Date
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Year: ${widget.research.publicationDate}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Journal
              if (widget.research.journal.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.book_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Journal/Publisher: ${widget.research.journal}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              if (widget.research.journal.isNotEmpty)
                const SizedBox(height: 12),

              // DOI
              if (widget.research.doi.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.link_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'DOI: ${widget.research.doi}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              if (widget.research.doi.isNotEmpty) const SizedBox(height: 16),

              // Abstract
              Text(
                'Abstract',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.research.abstract,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 16),

              // Keywords
              if (widget.research.keywords.isNotEmpty) ...[
                Text(
                  'Keywords',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.research.keywords.map((keyword) {
                    return Chip(
                      label: Text(keyword),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Statistics
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    Icons.download_outlined,
                    'Downloads',
                    _isLoadingMetrics
                        ? '...'
                        : (_downloadCount ?? 0).toString(),
                  ),
                  _buildStatItem(
                    context,
                    Icons.format_quote_outlined,
                    'Citations',
                    _isLoadingMetrics
                        ? '...'
                        : (_citationCount ?? 0).toString(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(widget.research.pdfUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    icon: const Icon(Icons.article, size: 18),
                    label: const Text('Download / View'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
      BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ],
    );
  }
}

class _ResearchCard extends StatelessWidget {
  final Research research;

  const _ResearchCard({required this.research});

  void _showResearchDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return _ResearchDetailsDialog(research: research);
      },
    );
  }

  Widget _buildImageWidget(String imageUrl, BuildContext context) {
    // Check if it's a network URL
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  Theme.of(context).colorScheme.primary.withOpacity(0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          );
        },
      );
    } else {
      // Local asset
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  Theme.of(context).colorScheme.primary.withOpacity(0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showResearchDetails(context),
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: 1.5,
          ),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.0),
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background image or fallback gradient
                if (research.thumbnailUrl.isNotEmpty)
                  _buildImageWidget(research.thumbnailUrl, context)
                else
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.7),
                          Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.4),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),

                // Overlay gradient for readability at bottom
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),

                // Read More button at top-right
                Positioned(
                  top: 12,
                  right: 12,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(research.pdfUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    icon: const Icon(Icons.article, size: 18),
                    label: const Text('View'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),

                // Research title, authors, and category grouped at bottom-left
                Positioned(
                  left: 12,
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withOpacity(0.85),
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            research.category,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Title
                        Text(
                          research.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Authors
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              size: 14,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                research.authors.join(', '),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      fontWeight: FontWeight.w500,
                                    ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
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
          ),
        ),
      ),
    );
  }
}

class _ResearchLoadingGrid extends StatelessWidget {
  const _ResearchLoadingGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Always show 3 columns when there's enough space, otherwise responsive
        int crossAxisCount;
        double childAspectRatio;

        if (constraints.maxWidth > 800) {
          // Desktop/Tablet: Always 3 columns
          crossAxisCount = 3;
          childAspectRatio = 0.85;
        } else {
          // Mobile: Single column
          crossAxisCount = 1;
          childAspectRatio = 1.4;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
          ),
          itemCount: 3,
          itemBuilder: (context, index) {
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyResearchState extends StatelessWidget {
  final bool hasFilters;

  const _EmptyResearchState({this.hasFilters = false});

  @override
  Widget build(BuildContext context) {
    final message = hasFilters
        ? 'No research outputs match your filters.'
        : 'No research outputs available yet.';
    final subtitle = hasFilters
        ? 'Try adjusting your Research & Knowledge or Research Areas filters.'
        : 'Check back later for new publications, briefs, projects, and reports.';
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 800;
        final bool isTablet = constraints.maxWidth > 600;

        return Container(
          padding: EdgeInsets.all(isDesktop
              ? 48
              : isTablet
                  ? 32
                  : 24),
          child: Column(
            children: [
              Icon(
                Icons.science,
                size: isDesktop
                    ? 64
                    : isTablet
                        ? 56
                        : 48,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              SizedBox(
                  height: isDesktop
                      ? 16
                      : isTablet
                          ? 12
                          : 8),
              Text(
                message,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: isDesktop
                          ? 24
                          : isTablet
                              ? 20
                              : 18,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
              ),
              SizedBox(height: isDesktop ? 8 : 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: isDesktop
                          ? 16
                          : isTablet
                              ? 14
                              : 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
