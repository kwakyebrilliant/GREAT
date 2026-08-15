import 'package:flutter/material.dart';
import '../models/research.dart';
import '../models/event.dart';
import '../models/team_member.dart';
import '../models/announcement.dart';
import '../services/announcement_service.dart';
import '../services/research_service.dart';
import '../services/event_service.dart';

class AppState extends ChangeNotifier {
  // Research data
  List<Research> _researchList = [];
  List<Research> _featuredResearch = [];
  bool _isLoadingResearch = false;

  // Events data
  List<Event> _eventsList = [];
  List<Event> _upcomingEvents = [];
  bool _isLoadingEvents = false;

  // Team data
  List<TeamMember> _teamMembers = [];
  bool _isLoadingTeam = false;

  // Announcements data
  List<Announcement> _announcementsList = [];
  List<Announcement> _featuredAnnouncements = [];
  bool _isLoadingAnnouncements = false;

  // Search functionality
  String _searchQuery = '';
  List<dynamic> _searchResults = [];

  // Getters
  List<Research> get researchList => _researchList;
  List<Research> get featuredResearch => _featuredResearch;
  bool get isLoadingResearch => _isLoadingResearch;

  List<Event> get eventsList => _eventsList;
  List<Event> get upcomingEvents => _upcomingEvents;
  bool get isLoadingEvents => _isLoadingEvents;

  List<TeamMember> get teamMembers => _teamMembers;
  bool get isLoadingTeam => _isLoadingTeam;

  List<Announcement> get announcementsList => _announcementsList;
  List<Announcement> get featuredAnnouncements => _featuredAnnouncements;
  bool get isLoadingAnnouncements => _isLoadingAnnouncements;

  String get searchQuery => _searchQuery;
  List<dynamic> get searchResults => _searchResults;

  // Research methods
  Future<void> loadResearch() async {
    _isLoadingResearch = true;
    notifyListeners();

    try {
      // Load research from Firebase
      _researchList = await _researchService.getResearch();

      // Update featured research (first 3)
      _updateFeaturedResearch();
    } catch (e) {
      // If there's an error loading from Firebase, set empty list
      _researchList = [];
      _featuredResearch = [];
      // Log error for debugging
      debugPrint('Error loading research from Firebase: $e');
    } finally {
      _isLoadingResearch = false;
      notifyListeners();
    }
  }

  // Events methods
  Future<void> loadEvents() async {
    _isLoadingEvents = true;
    notifyListeners();

    try {
      // Load events from Firebase
      _eventsList = await _eventService.getEvents();

      // Update upcoming events (first 3)
      _updateUpcomingEvents();
    } catch (e) {
      // If there's an error loading from Firebase, set empty list
      _eventsList = [];
      _upcomingEvents = [];
      // Log error for debugging
      debugPrint('Error loading events from Firebase: $e');
    } finally {
      _isLoadingEvents = false;
      notifyListeners();
    }
  }

  // Team methods
  Future<void> loadTeam() async {
    _isLoadingTeam = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(seconds: 1));

    _teamMembers = [
      TeamMember(
        id: '1',
        name: 'Dr. Sarah Johnson',
        title: 'Director of Research',
        bio:
            'Dr. Johnson has over 15 years of experience in climate research and policy development.',
        email: 'sarah.johnson@greatresearch.org',
        phone: '+1-555-0123',
        profileImageUrl: '',
        department: 'Environmental Science',
        specializations: [
          'Climate Change',
          'Environmental Policy',
          'Data Analysis'
        ],
        education: 'PhD in Environmental Science, MIT',
        socialLinks: [
          'https://linkedin.com/in/sarahjohnson',
          'https://twitter.com/sarahjohnson'
        ],
        isActive: true,
      ),
      TeamMember(
        id: '2',
        name: 'Prof. Michael Chen',
        title: 'Head of Energy Research',
        bio:
            'Professor Chen specializes in renewable energy systems and sustainable development.',
        email: 'michael.chen@greatresearch.org',
        phone: '+1-555-0124',
        profileImageUrl: '',
        department: 'Energy Systems',
        specializations: [
          'Renewable Energy',
          'Sustainable Development',
          'Engineering'
        ],
        education: 'PhD in Mechanical Engineering, Stanford',
        socialLinks: ['https://linkedin.com/in/michaelchen'],
        isActive: true,
      ),
    ];

    _isLoadingTeam = false;
    notifyListeners();
  }

  // Announcement methods
  Future<void> loadAnnouncements() async {
    _isLoadingAnnouncements = true;
    notifyListeners();

    try {
      // Load announcements from Firebase
      _announcementsList = await _announcementService.getAnnouncements();

      // Filter out expired announcements
      _announcementsList = _announcementsList
          .where((announcement) => !announcement.isExpired)
          .toList();

      // Set featured announcements (pinned and recent)
      _updateFeaturedAnnouncements();
    } catch (e) {
      // If there's an error loading from Firebase, set empty list
      _announcementsList = [];
      _featuredAnnouncements = [];
      // Log error for debugging
      debugPrint('Error loading announcements from Firebase: $e');
    } finally {
      _isLoadingAnnouncements = false;
      notifyListeners();
    }
  }

  // Search methods
  void setSearchQuery(String query, {String? pageContext}) {
    _searchQuery = query;
    performSearch(pageContext: pageContext);
    notifyListeners();
  }

  // Check if search query is for dashboard
  bool get isSearchingForDashboard {
    return _searchQuery.toLowerCase().contains('dashboard') ||
        _searchQuery.toLowerCase().contains('admin');
  }

  void performSearch({String? pageContext}) {
    if (_searchQuery.isEmpty) {
      _searchResults = [];
      return;
    }

    final query = _searchQuery.toLowerCase();
    _searchResults = [];

    // If page context is specified, search only in that context
    if (pageContext != null) {
      switch (pageContext.toLowerCase()) {
        case 'research':
          _searchResults = _researchList
              .where((research) =>
                  research.title.toLowerCase().contains(query) ||
                  research.abstract.toLowerCase().contains(query) ||
                  research.keywords
                      .any((keyword) => keyword.toLowerCase().contains(query)))
              .toList();
          break;
        case 'events':
          _searchResults = _eventsList
              .where((event) =>
                  event.title.toLowerCase().contains(query) ||
                  event.description.toLowerCase().contains(query))
              .toList();
          break;
        case 'announcements':
          _searchResults = _announcementsList
              .where((announcement) =>
                  announcement.title.toLowerCase().contains(query) ||
                  announcement.content.toLowerCase().contains(query) ||
                  announcement.author.toLowerCase().contains(query))
              .toList();
          break;
        case 'about':
          // For about page, search in team members
          _searchResults = _teamMembers
              .where((member) =>
                  member.name.toLowerCase().contains(query) ||
                  member.title.toLowerCase().contains(query) ||
                  member.bio.toLowerCase().contains(query))
              .toList();
          break;
        default:
          // For home page, search in all content
          _searchResults = [
            ..._researchList.where((research) =>
                research.title.toLowerCase().contains(query) ||
                research.abstract.toLowerCase().contains(query) ||
                research.keywords
                    .any((keyword) => keyword.toLowerCase().contains(query))),
            ..._eventsList.where((event) =>
                event.title.toLowerCase().contains(query) ||
                event.description.toLowerCase().contains(query)),
            ..._announcementsList.where((announcement) =>
                announcement.title.toLowerCase().contains(query) ||
                announcement.content.toLowerCase().contains(query) ||
                announcement.author.toLowerCase().contains(query)),
          ];
      }
    } else {
      // Global search - search in all content
      _searchResults = [
        ..._researchList.where((research) =>
            research.title.toLowerCase().contains(query) ||
            research.abstract.toLowerCase().contains(query) ||
            research.keywords
                .any((keyword) => keyword.toLowerCase().contains(query))),
        ..._eventsList.where((event) =>
            event.title.toLowerCase().contains(query) ||
            event.description.toLowerCase().contains(query)),
        ..._announcementsList.where((announcement) =>
            announcement.title.toLowerCase().contains(query) ||
            announcement.content.toLowerCase().contains(query) ||
            announcement.author.toLowerCase().contains(query)),
      ];
    }
  }

  // CRUD Methods for Research
  final ResearchService _researchService = ResearchService();

  Future<void> addResearch(Research research) async {
    try {
      // Save to Firebase
      await _researchService.addResearch(research);

      // Reload research from Firebase to ensure consistency
      await loadResearch();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to add research: $e');
    }
  }

  Future<void> updateResearch(Research research) async {
    try {
      // Update in Firebase
      await _researchService.updateResearch(research);

      // Reload research from Firebase to ensure consistency
      await loadResearch();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to update research: $e');
    }
  }

  Future<void> deleteResearch(String researchId) async {
    try {
      // Delete from Firebase
      await _researchService.deleteResearch(researchId);

      // Reload research from Firebase to ensure consistency
      await loadResearch();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to delete research: $e');
    }
  }

  void _updateFeaturedResearch() {
    _featuredResearch = _researchList.take(3).toList();
  }

  // CRUD Methods for Events
  final EventService _eventService = EventService();

  Future<void> addEvent(Event event) async {
    try {
      // Save to Firebase
      await _eventService.addEvent(event);

      // Reload events from Firebase to ensure consistency
      await loadEvents();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to add event: $e');
    }
  }

  Future<void> updateEvent(Event event) async {
    try {
      // Update in Firebase
      await _eventService.updateEvent(event);

      // Reload events from Firebase to ensure consistency
      await loadEvents();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to update event: $e');
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      // Delete from Firebase
      await _eventService.deleteEvent(eventId);

      // Reload events from Firebase to ensure consistency
      await loadEvents();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to delete event: $e');
    }
  }

  void _updateUpcomingEvents() {
    _upcomingEvents = _eventsList
        .where((event) => event.startDate.isAfter(DateTime.now()))
        .take(3)
        .toList();
  }

  // CRUD Methods for Announcements
  final AnnouncementService _announcementService = AnnouncementService();

  Future<void> addAnnouncement(Announcement announcement) async {
    try {
      // Save to Firebase
      await _announcementService.addAnnouncement(announcement);

      // Reload announcements from Firebase to ensure consistency
      await loadAnnouncements();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to add announcement: $e');
    }
  }

  Future<void> updateAnnouncement(Announcement announcement) async {
    try {
      // Update in Firebase
      await _announcementService.updateAnnouncement(announcement);

      // Reload announcements from Firebase to ensure consistency
      await loadAnnouncements();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to update announcement: $e');
    }
  }

  Future<void> deleteAnnouncement(String announcementId) async {
    try {
      // Delete from Firebase
      await _announcementService.deleteAnnouncement(announcementId);

      // Reload announcements from Firebase to ensure consistency
      await loadAnnouncements();
    } catch (e) {
      // Re-throw to allow UI to handle error
      throw Exception('Failed to delete announcement: $e');
    }
  }

  void _updateFeaturedAnnouncements() {
    _featuredAnnouncements = _announcementsList
        .where((announcement) => announcement.isPinned || announcement.isRecent)
        .take(3)
        .toList();
  }

  // Increment view count for an announcement
  Future<void> incrementAnnouncementViewCount(String announcementId) async {
    try {
      // Increment in Firebase
      await _announcementService.incrementViewCount(announcementId);

      // Update local state
      final index =
          _announcementsList.indexWhere((a) => a.id == announcementId);
      if (index != -1) {
        final announcement = _announcementsList[index];
        _announcementsList[index] = Announcement(
          id: announcement.id,
          title: announcement.title,
          content: announcement.content,
          author: announcement.author,
          publishDate: announcement.publishDate,
          expiryDate: announcement.expiryDate,
          type: announcement.type,
          priority: announcement.priority,
          tags: announcement.tags,
          imageUrl: announcement.imageUrl,
          isPinned: announcement.isPinned,
          viewCount: announcement.viewCount + 1,
        );
        _updateFeaturedAnnouncements();
        notifyListeners();
      }
    } catch (e) {
      // Log error but don't throw - view count increment shouldn't block UI
      debugPrint('Error incrementing view count: $e');
    }
  }

  // Initialize all data
  Future<void> initializeApp() async {
    await Future.wait([
      loadResearch(),
      loadEvents(),
      loadTeam(),
      loadAnnouncements(),
    ]);
  }
}
