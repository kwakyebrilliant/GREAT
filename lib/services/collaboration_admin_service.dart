import 'package:cloud_firestore/cloud_firestore.dart';

class CollaborationAdminService {
  CollaborationAdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Map<String, dynamic>>> getInquiries() async {
    final snapshot = await _firestore
        .collection('collaborationInquiries')
        .orderBy('submittedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => {...doc.data(), 'id': doc.id})
        .toList();
  }
}
