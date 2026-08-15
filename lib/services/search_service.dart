import '../models/research.dart';
import '../models/event.dart';
import '../models/announcement.dart';
import 'research_service.dart';
import 'event_service.dart';
import 'announcement_service.dart';

enum SearchResultType {
  research,
  event,
  announcement,
}

class SearchResult {
  final SearchResultType type;
  final dynamic data;
  final String title;
  final String subtitle;
  final String? imageUrl;

  SearchResult({
    required this.type,
    required this.data,
    required this.title,
    required this.subtitle,
    this.imageUrl,
  });
}

class SearchService {
  final ResearchService _researchService = ResearchService();
  final EventService _eventService = EventService();
  final AnnouncementService _announcementService = AnnouncementService();

  /// Search across all content types
  Future<List<SearchResult>> searchAll(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final searchTerm = query.toLowerCase().trim();
    final results = <SearchResult>[];

    // Search research
    try {
      final researchList = await _researchService.getResearch();
      for (final research in researchList) {
        if (_matchesResearch(research, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.research,
            data: research,
            title: research.title,
            subtitle: research.authors.isNotEmpty
                ? research.authors.join(', ')
                : research.journal,
            imageUrl: research.thumbnailUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    // Search events
    try {
      final eventsList = await _eventService.getEvents();
      for (final event in eventsList) {
        if (_matchesEvent(event, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.event,
            data: event,
            title: event.title,
            subtitle: event.location,
            imageUrl: event.thumbnailUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    // Search announcements
    try {
      final announcementsList = await _announcementService.getAnnouncements();
      for (final announcement in announcementsList) {
        // Skip expired announcements
        if (announcement.isExpired) continue;
        
        if (_matchesAnnouncement(announcement, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.announcement,
            data: announcement,
            title: announcement.title,
            subtitle: announcement.author,
            imageUrl: announcement.imageUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    // Sort results by relevance (title matches first, then content matches)
    results.sort((a, b) {
      final aTitleMatch = a.title.toLowerCase().contains(searchTerm);
      final bTitleMatch = b.title.toLowerCase().contains(searchTerm);
      
      if (aTitleMatch && !bTitleMatch) return -1;
      if (!aTitleMatch && bTitleMatch) return 1;
      return 0;
    });

    return results;
  }

  /// Search only in research
  Future<List<SearchResult>> searchResearch(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final searchTerm = query.toLowerCase().trim();
    final results = <SearchResult>[];

    try {
      final researchList = await _researchService.getResearch();
      for (final research in researchList) {
        if (_matchesResearch(research, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.research,
            data: research,
            title: research.title,
            subtitle: research.authors.isNotEmpty
                ? research.authors.join(', ')
                : research.journal,
            imageUrl: research.thumbnailUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    return results;
  }

  /// Search only in events
  Future<List<SearchResult>> searchEvents(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final searchTerm = query.toLowerCase().trim();
    final results = <SearchResult>[];

    try {
      final eventsList = await _eventService.getEvents();
      for (final event in eventsList) {
        if (_matchesEvent(event, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.event,
            data: event,
            title: event.title,
            subtitle: event.location,
            imageUrl: event.thumbnailUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    return results;
  }

  /// Search only in announcements
  Future<List<SearchResult>> searchAnnouncements(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final searchTerm = query.toLowerCase().trim();
    final results = <SearchResult>[];

    try {
      final announcementsList = await _announcementService.getAnnouncements();
      for (final announcement in announcementsList) {
        if (announcement.isExpired) continue;
        
        if (_matchesAnnouncement(announcement, searchTerm)) {
          results.add(SearchResult(
            type: SearchResultType.announcement,
            data: announcement,
            title: announcement.title,
            subtitle: announcement.author,
            imageUrl: announcement.imageUrl,
          ));
        }
      }
    } catch (e) {
      // Silently handle errors
    }

    return results;
  }

  bool _matchesResearch(Research research, String searchTerm) {
    return research.title.toLowerCase().contains(searchTerm) ||
        research.abstract.toLowerCase().contains(searchTerm) ||
        research.journal.toLowerCase().contains(searchTerm) ||
        research.authors.any((author) =>
            author.toLowerCase().contains(searchTerm)) ||
        research.keywords.any((keyword) =>
            keyword.toLowerCase().contains(searchTerm)) ||
        research.category.toLowerCase().contains(searchTerm);
  }

  bool _matchesEvent(Event event, String searchTerm) {
    return event.title.toLowerCase().contains(searchTerm) ||
        event.description.toLowerCase().contains(searchTerm) ||
        event.location.toLowerCase().contains(searchTerm) ||
        event.category.toLowerCase().contains(searchTerm) ||
        event.organizer.toLowerCase().contains(searchTerm) ||
        event.speakers.any((speaker) =>
            speaker.toLowerCase().contains(searchTerm));
  }

  bool _matchesAnnouncement(Announcement announcement, String searchTerm) {
    return announcement.title.toLowerCase().contains(searchTerm) ||
        announcement.content.toLowerCase().contains(searchTerm) ||
        announcement.author.toLowerCase().contains(searchTerm) ||
        announcement.tags.any((tag) =>
            tag.toLowerCase().contains(searchTerm)) ||
        announcement.type.displayName.toLowerCase().contains(searchTerm);
  }
}
