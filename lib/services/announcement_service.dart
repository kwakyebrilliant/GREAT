import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement.dart';

class AnnouncementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'announcements';

  // Add announcement to Firestore
  Future<void> addAnnouncement(Announcement announcement) async {
    try {
      final announcementData = announcement.toJson();

      // Convert DateTime strings to Timestamps for Firestore
      announcementData['publishDate'] =
          Timestamp.fromDate(announcement.publishDate);
      if (announcement.expiryDate != null) {
        announcementData['expiryDate'] =
            Timestamp.fromDate(announcement.expiryDate!);
      } else {
        announcementData['expiryDate'] = null;
      }
      
      // Add createdAt timestamp if not already set
      if (announcement.createdAt != null) {
        announcementData['createdAt'] = Timestamp.fromDate(announcement.createdAt!);
      } else {
        announcementData['createdAt'] = FieldValue.serverTimestamp();
      }

      // Use the announcement ID as the document ID
      await _firestore
          .collection(_collectionName)
          .doc(announcement.id)
          .set(announcementData);
    } catch (e) {
      throw Exception('Failed to add announcement: $e');
    }
  }

  // Update announcement in Firestore
  Future<void> updateAnnouncement(Announcement announcement) async {
    try {
      final announcementData = announcement.toJson();

      // Convert DateTime strings to Timestamps for Firestore
      announcementData['publishDate'] =
          Timestamp.fromDate(announcement.publishDate);
      if (announcement.expiryDate != null) {
        announcementData['expiryDate'] =
            Timestamp.fromDate(announcement.expiryDate!);
      } else {
        announcementData['expiryDate'] = null;
      }

      await _firestore
          .collection(_collectionName)
          .doc(announcement.id)
          .update(announcementData);
    } catch (e) {
      throw Exception('Failed to update announcement: $e');
    }
  }

  // Delete announcement from Firestore
  Future<void> deleteAnnouncement(String announcementId) async {
    try {
      await _firestore.collection(_collectionName).doc(announcementId).delete();
    } catch (e) {
      throw Exception('Failed to delete announcement: $e');
    }
  }

  // Get all announcements from Firestore
  Future<List<Announcement>> getAnnouncements() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .orderBy('publishDate', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        // Convert Firestore Timestamps to ISO strings for fromJson
        if (data['publishDate'] is Timestamp) {
          data['publishDate'] =
              (data['publishDate'] as Timestamp).toDate().toIso8601String();
        }
        if (data['expiryDate'] is Timestamp) {
          data['expiryDate'] =
              (data['expiryDate'] as Timestamp).toDate().toIso8601String();
        }
        if (data['createdAt'] is Timestamp) {
          data['createdAt'] = (data['createdAt'] as Timestamp);
        }
        return Announcement.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get announcements: $e');
    }
  }

  // Get a single announcement by ID
  Future<Announcement?> getAnnouncementById(String announcementId) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(announcementId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        // Convert Firestore Timestamps to ISO strings for fromJson
        if (data['publishDate'] is Timestamp) {
          data['publishDate'] =
              (data['publishDate'] as Timestamp).toDate().toIso8601String();
        }
        if (data['expiryDate'] is Timestamp) {
          data['expiryDate'] =
              (data['expiryDate'] as Timestamp).toDate().toIso8601String();
        }
        return Announcement.fromJson(data);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get announcement: $e');
    }
  }

  // Increment view count for an announcement
  Future<void> incrementViewCount(String announcementId) async {
    try {
      await _firestore.collection(_collectionName).doc(announcementId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment view count: $e');
    }
  }

  // Stream announcements for real-time updates
  Stream<List<Announcement>> getAnnouncementsStream() {
    return _firestore
        .collection(_collectionName)
        .orderBy('publishDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Convert Firestore Timestamps to ISO strings for fromJson
        if (data['publishDate'] is Timestamp) {
          data['publishDate'] =
              (data['publishDate'] as Timestamp).toDate().toIso8601String();
        }
        if (data['expiryDate'] is Timestamp) {
          data['expiryDate'] =
              (data['expiryDate'] as Timestamp).toDate().toIso8601String();
        }
        return Announcement.fromJson(data);
      }).toList();
    });
  }
}
