import 'package:cloud_firestore/cloud_firestore.dart';

class PlatformActivity {
  final DateTime date;
  final int activityCount; // Total activity for the day

  PlatformActivity({
    required this.date,
    required this.activityCount,
  });

  factory PlatformActivity.fromJson(Map<String, dynamic> json) {
    return PlatformActivity(
      date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      activityCount: (json['activityCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': Timestamp.fromDate(date),
      'activityCount': activityCount,
    };
  }
}

// Helper class for daily activity aggregation
class DailyActivity {
  final DateTime date;
  final int researchViews;
  final int eventRegistrations;
  final int announcementViews;
  final int newContent;

  DailyActivity({
    required this.date,
    this.researchViews = 0,
    this.eventRegistrations = 0,
    this.announcementViews = 0,
    this.newContent = 0,
  });

  int get totalActivity =>
      researchViews + eventRegistrations + announcementViews + newContent;
}
