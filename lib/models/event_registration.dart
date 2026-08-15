import 'package:cloud_firestore/cloud_firestore.dart';

class EventRegistration {
  final String id;
  final String eventId;
  final String eventTitle;
  final String name;
  final String email;
  final String? phone;
  final String? organization;
  final String? notes;
  final DateTime registeredAt;
  final String? userId; // Optional: if user is authenticated

  EventRegistration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.name,
    required this.email,
    this.phone,
    this.organization,
    this.notes,
    required this.registeredAt,
    this.userId,
  });

  factory EventRegistration.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateValue) {
      if (dateValue == null) {
        return DateTime.now();
      }
      if (dateValue is Timestamp) {
        return dateValue.toDate();
      }
      try {
        if (dateValue is String) {
          return DateTime.parse(dateValue);
        }
        return DateTime.now();
      } catch (e) {
        return DateTime.now();
      }
    }

    return EventRegistration(
      id: json['id'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      eventTitle: json['eventTitle'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      organization: json['organization'] as String?,
      notes: json['notes'] as String?,
      registeredAt: parseDate(json['registeredAt']),
      userId: json['userId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'name': name,
      'email': email,
      'phone': phone,
      'organization': organization,
      'notes': notes,
      'registeredAt': Timestamp.fromDate(registeredAt),
      'userId': userId,
    };
  }
}
