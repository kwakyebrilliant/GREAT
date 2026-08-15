import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'events';

  // Add event to Firestore
  Future<void> addEvent(Event event) async {
    try {
      final eventData = event.toJson();
      // Convert DateTime to Timestamp for Firestore
      eventData['startDate'] = Timestamp.fromDate(event.startDate);
      eventData['endDate'] = Timestamp.fromDate(event.endDate);
      
      // Add createdAt timestamp if not already set
      if (event.createdAt != null) {
        eventData['createdAt'] = Timestamp.fromDate(event.createdAt!);
      } else {
        eventData['createdAt'] = FieldValue.serverTimestamp();
      }

      await _firestore
          .collection(_collectionName)
          .doc(event.id)
          .set(eventData);
    } catch (e) {
      throw Exception('Failed to add event: $e');
    }
  }

  // Update event in Firestore
  Future<void> updateEvent(Event event) async {
    try {
      final eventData = event.toJson();
      // Convert DateTime to Timestamp for Firestore
      eventData['startDate'] = Timestamp.fromDate(event.startDate);
      eventData['endDate'] = Timestamp.fromDate(event.endDate);

      await _firestore
          .collection(_collectionName)
          .doc(event.id)
          .update(eventData);
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete event from Firestore
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection(_collectionName).doc(eventId).delete();
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  // Get all events from Firestore
  Future<List<Event>> getEvents() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .orderBy('startDate', descending: false)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        // Handle createdAt timestamp from Firestore
        if (data['createdAt'] is Timestamp) {
          data['createdAt'] = (data['createdAt'] as Timestamp).toDate().toIso8601String();
        }
        // Pass Timestamp directly - Event.fromJson handles it
        return Event.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get events: $e');
    }
  }

  // Get a single event by ID
  Future<Event?> getEventById(String eventId) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(eventId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        // Pass Timestamp directly - Event.fromJson handles it
        return Event.fromJson(data);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get event: $e');
    }
  }

  // Stream events for real-time updates
  Stream<List<Event>> getEventsStream() {
    return _firestore
        .collection(_collectionName)
        .orderBy('startDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Pass Timestamp directly - Event.fromJson handles it
        return Event.fromJson(data);
      }).toList();
    });
  }
}
