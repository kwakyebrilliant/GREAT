import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final String? virtualLink;
  final String category;
  final String thumbnailUrl;
  final int maxAttendees;
  final int currentAttendees;
  final bool isRegistrationOpen;
  final List<String> speakers;
  final String organizer;
  final DateTime? createdAt;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.virtualLink,
    required this.category,
    required this.thumbnailUrl,
    required this.maxAttendees,
    this.currentAttendees = 0,
    this.isRegistrationOpen = true,
    this.speakers = const [],
    required this.organizer,
    this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    // Handle Timestamp from Firestore or ISO string
    DateTime parseDate(dynamic dateValue) {
      if (dateValue == null) {
        return DateTime.now();
      }
      // Check if it's a Timestamp (from Firestore)
      if (dateValue is Timestamp) {
        return dateValue.toDate();
      }
      // Try parsing as ISO string
      try {
        if (dateValue is String) {
          return DateTime.parse(dateValue);
        }
        return DateTime.now();
      } catch (e) {
        return DateTime.now();
      }
    }

    return Event(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      location: json['location'] as String? ?? '',
      virtualLink: json['virtualLink'] as String?,
      category: json['category'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      maxAttendees: json['maxAttendees'] as int? ?? 0,
      currentAttendees: json['currentAttendees'] as int? ?? 0,
      isRegistrationOpen: json['isRegistrationOpen'] as bool? ?? true,
      speakers: List<String>.from(json['speakers'] as List<dynamic>? ?? []),
      organizer: json['organizer'] as String? ?? '',
      createdAt: json['createdAt'] != null ? parseDate(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'location': location,
      'virtualLink': virtualLink,
      'category': category,
      'thumbnailUrl': thumbnailUrl,
      'maxAttendees': maxAttendees,
      'currentAttendees': currentAttendees,
      'isRegistrationOpen': isRegistrationOpen,
      'speakers': speakers,
      'organizer': organizer,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isPast => endDate.isBefore(DateTime.now());
  bool get isOngoing =>
      startDate.isBefore(DateTime.now()) && endDate.isAfter(DateTime.now());
}
