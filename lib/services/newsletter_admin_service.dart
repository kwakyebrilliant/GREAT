import 'package:cloud_firestore/cloud_firestore.dart';

class NewsletterAdminService {
  NewsletterAdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Map<String, dynamic>>> getSubscribers() async {
    final snapshot = await _firestore
        .collection('newsletterSubscribers')
        .orderBy('subscribedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => {...doc.data(), 'id': doc.id})
        .toList();
  }
}
