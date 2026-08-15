import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/research.dart';

class ResearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'research';

  // Add research to Firestore
  Future<void> addResearch(Research research) async {
    try {
      final researchData = research.toJson();

      // Use the research ID as the document ID
      await _firestore
          .collection(_collectionName)
          .doc(research.id)
          .set(researchData);
    } catch (e) {
      throw Exception('Failed to add research: $e');
    }
  }

  // Update research in Firestore
  Future<void> updateResearch(Research research) async {
    try {
      final researchData = research.toJson();

      await _firestore
          .collection(_collectionName)
          .doc(research.id)
          .update(researchData);
    } catch (e) {
      throw Exception('Failed to update research: $e');
    }
  }

  // Delete research from Firestore
  Future<void> deleteResearch(String researchId) async {
    try {
      await _firestore.collection(_collectionName).doc(researchId).delete();
    } catch (e) {
      throw Exception('Failed to delete research: $e');
    }
  }

  // Get all research from Firestore
  Future<List<Research>> getResearch() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .orderBy('publicationDate', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Research.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get research: $e');
    }
  }

  // Get a single research by ID
  Future<Research?> getResearchById(String researchId) async {
    try {
      final doc =
          await _firestore.collection(_collectionName).doc(researchId).get();

      if (doc.exists) {
        return Research.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get research: $e');
    }
  }

  // Increment download count for a research
  Future<void> incrementDownloadCount(String researchId) async {
    try {
      await _firestore.collection(_collectionName).doc(researchId).update({
        'downloadCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment download count: $e');
    }
  }

  // Increment citation count for a research
  Future<void> incrementCitationCount(String researchId) async {
    try {
      await _firestore.collection(_collectionName).doc(researchId).update({
        'citationCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment citation count: $e');
    }
  }

  // Stream research for real-time updates
  Stream<List<Research>> getResearchStream() {
    return _firestore
        .collection(_collectionName)
        .orderBy('publicationDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Research.fromJson(doc.data());
      }).toList();
    });
  }
}
