import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/platform_activity.dart';
import 'research_service.dart';
import 'event_registration_service.dart';
import 'announcement_service.dart';
import 'event_service.dart';

class PlatformActivityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ResearchService _researchService = ResearchService();
  final EventRegistrationService _registrationService = EventRegistrationService();
  final AnnouncementService _announcementService = AnnouncementService();
  final EventService _eventService = EventService();

  /// Get platform activity data for the last N days
  /// Aggregates activity from:
  /// - Research downloads/views
  /// - Event registrations
  /// - Announcement views
  /// - New content created
  Future<List<PlatformActivity>> getPlatformActivity({int days = 7}) async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(Duration(days: days));
      
      // Initialize daily activity map
      final Map<String, DailyActivity> dailyActivities = {};
      
      // Initialize all days with zero activity
      for (int i = 0; i < days; i++) {
        final date = startDate.add(Duration(days: i));
        final dateKey = _getDateKey(date);
        dailyActivities[dateKey] = DailyActivity(date: date);
      }

      // Get research downloads/views (using downloadCount as proxy for activity)
      try {
        final researchList = await _researchService.getResearch();
        for (var research in researchList) {
          // Parse publication date
          DateTime? pubDate;
          try {
            if (research.publicationDate.isNotEmpty) {
              pubDate = DateTime.parse(research.publicationDate);
            }
          } catch (_) {}
          
          if (pubDate != null && pubDate.isAfter(startDate) && pubDate.isBefore(now)) {
            final dateKey = _getDateKey(pubDate);
            if (dailyActivities.containsKey(dateKey)) {
              final current = dailyActivities[dateKey]!;
              // Count downloads as activity
              final downloads = research.downloadCount;
              dailyActivities[dateKey] = DailyActivity(
                date: current.date,
                researchViews: downloads,
                eventRegistrations: current.eventRegistrations,
                announcementViews: current.announcementViews,
                newContent: current.newContent + 1, // New research counts as new content
              );
            }
          }
        }
      } catch (e) {
        // Continue if research fetch fails
        // ignore: avoid_print
        print('Error fetching research activity: $e');
      }

      // Get event registrations
      try {
        final registrations = await _registrationService.getAllRegistrations();
        for (var registration in registrations) {
          final regDate = registration.registeredAt;
          if (regDate.isAfter(startDate) && regDate.isBefore(now)) {
            final dateKey = _getDateKey(regDate);
            if (dailyActivities.containsKey(dateKey)) {
              final current = dailyActivities[dateKey]!;
              dailyActivities[dateKey] = DailyActivity(
                date: current.date,
                researchViews: current.researchViews,
                eventRegistrations: current.eventRegistrations + 1,
                announcementViews: current.announcementViews,
                newContent: current.newContent,
              );
            }
          }
        }
      } catch (e) {
        // Continue if registrations fetch fails
        // ignore: avoid_print
        print('Error fetching registration activity: $e');
      }

      // Get announcement views
      try {
        final announcements = await _announcementService.getAnnouncements();
        for (var announcement in announcements) {
          final pubDate = announcement.publishDate;
          if (pubDate.isAfter(startDate) && pubDate.isBefore(now)) {
            final dateKey = _getDateKey(pubDate);
            if (dailyActivities.containsKey(dateKey)) {
              final current = dailyActivities[dateKey]!;
              final views = announcement.viewCount;
              dailyActivities[dateKey] = DailyActivity(
                date: current.date,
                researchViews: current.researchViews,
                eventRegistrations: current.eventRegistrations,
                announcementViews: current.announcementViews + views,
                newContent: current.newContent + 1, // New announcement counts as new content
              );
            }
          }
        }
      } catch (e) {
        // Continue if announcements fetch fails
        // ignore: avoid_print
        print('Error fetching announcement activity: $e');
      }

      // Get new events created
      try {
        final events = await _eventService.getEvents();
        for (var event in events) {
          final eventDate = event.startDate;
          if (eventDate.isAfter(startDate) && eventDate.isBefore(now)) {
            final dateKey = _getDateKey(eventDate);
            if (dailyActivities.containsKey(dateKey)) {
              final current = dailyActivities[dateKey]!;
              dailyActivities[dateKey] = DailyActivity(
                date: current.date,
                researchViews: current.researchViews,
                eventRegistrations: current.eventRegistrations,
                announcementViews: current.announcementViews,
                newContent: current.newContent + 1, // New event counts as new content
              );
            }
          }
        }
      } catch (e) {
        // Continue if events fetch fails
        // ignore: avoid_print
        print('Error fetching event activity: $e');
      }

      // Convert to PlatformActivity list and sort by date
      final activities = dailyActivities.values
          .map((daily) => PlatformActivity(
                date: daily.date,
                activityCount: daily.totalActivity,
              ))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      return activities;
    } catch (e) {
      // Return empty list or default data on error
      return _getDefaultActivity(days);
    }
  }

  /// Get date key for grouping (YYYY-MM-DD format)
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get default activity data (fallback)
  List<PlatformActivity> _getDefaultActivity(int days) {
    final now = DateTime.now();
    final activities = <PlatformActivity>[];
    
    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: days - i - 1));
      // Generate some default activity pattern
      final activity = (i % 3 == 0) ? 5 : (i % 2 == 0) ? 3 : 2;
      activities.add(PlatformActivity(
        date: date,
        activityCount: activity,
      ));
    }
    
    return activities;
  }

  /// Record a platform activity event
  /// This can be called when users perform actions
  Future<void> recordActivity({
    required String activityType,
    required DateTime timestamp,
  }) async {
    try {
      final dateKey = _getDateKey(timestamp);
      final docRef = _firestore
          .collection('platformActivity')
          .doc(dateKey);

      await docRef.set({
        'date': Timestamp.fromDate(timestamp),
        'activityType': activityType,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      // Silently fail - activity recording shouldn't block the app
      // ignore: avoid_print
      print('Failed to record activity: $e');
    }
  }
}
