import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_registration.dart';
import 'event_service.dart';

class EventRegistrationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'eventRegistrations';
  final EventService _eventService = EventService();

  /// Register a user for an event
  /// This will:
  /// 1. Save the registration to Firestore
  /// 2. Increment the event's currentAttendees count
  /// 3. Check if the event is full
  Future<void> registerForEvent(EventRegistration registration) async {
    try {
      // Check if user is already registered for this event
      final existingRegistration = await _firestore
          .collection(_collectionName)
          .where('eventId', isEqualTo: registration.eventId)
          .where('email', isEqualTo: registration.email)
          .limit(1)
          .get();

      if (existingRegistration.docs.isNotEmpty) {
        throw Exception('You are already registered for this event');
      }

      // Get the event to check capacity
      final event = await _eventService.getEventById(registration.eventId);
      if (event == null) {
        throw Exception('Event not found');
      }

      if (!event.isRegistrationOpen) {
        throw Exception('Registration is closed for this event');
      }

      if (event.currentAttendees >= event.maxAttendees) {
        throw Exception('Event is full. No more spots available.');
      }

      // Save registration to Firestore
      await _firestore
          .collection(_collectionName)
          .doc(registration.id)
          .set(registration.toJson());

      // Increment the event's currentAttendees count
      await _firestore
          .collection('events')
          .doc(registration.eventId)
          .update({
        'currentAttendees': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to register for event: ${e.toString()}');
    }
  }

  /// Get all registrations (for admin dashboard)
  Future<List<EventRegistration>> getAllRegistrations() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .orderBy('registeredAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EventRegistration.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get all registrations: ${e.toString()}');
    }
  }

  /// Get all registrations for a specific event
  Future<List<EventRegistration>> getRegistrationsForEvent(
      String eventId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('eventId', isEqualTo: eventId)
          .orderBy('registeredAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EventRegistration.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get registrations: ${e.toString()}');
    }
  }

  /// Get all registrations by a user (by email)
  Future<List<EventRegistration>> getRegistrationsByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('email', isEqualTo: email)
          .orderBy('registeredAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return EventRegistration.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get user registrations: ${e.toString()}');
    }
  }

  /// Check if a user is already registered for an event
  Future<bool> isRegistered(String eventId, String email) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('eventId', isEqualTo: eventId)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Cancel a registration
  Future<void> cancelRegistration(String registrationId, String eventId) async {
    try {
      // Delete the registration
      await _firestore
          .collection(_collectionName)
          .doc(registrationId)
          .delete();

      // Decrement the event's currentAttendees count
      await _firestore.collection('events').doc(eventId).update({
        'currentAttendees': FieldValue.increment(-1),
      });
    } catch (e) {
      throw Exception('Failed to cancel registration: ${e.toString()}');
    }
  }

  /// Stream registrations for a specific event (real-time updates)
  Stream<List<EventRegistration>> getRegistrationsStream(String eventId) {
    return _firestore
        .collection(_collectionName)
        .where('eventId', isEqualTo: eventId)
        .orderBy('registeredAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return EventRegistration.fromJson(data);
      }).toList();
    });
  }
}
