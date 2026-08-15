import 'package:cloud_firestore/cloud_firestore.dart';

class NewsletterService {
  NewsletterService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final String _collectionName = 'newsletterSubscribers';

  static final RegExp _emailPattern =
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  bool isValidEmail(String email) {
    return _emailPattern.hasMatch(email.trim());
  }

  Future<void> subscribe(String email) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw Exception('Please enter your email address');
    }

    if (!isValidEmail(normalizedEmail)) {
      throw Exception('Please enter a valid email address');
    }

    final docRef =
        _firestore.collection(_collectionName).doc(normalizedEmail);
    final existing = await docRef.get();

    if (existing.exists) {
      throw Exception('This email is already subscribed to our newsletter');
    }

    await docRef.set({
      'email': normalizedEmail,
      'subscribedAt': FieldValue.serverTimestamp(),
      'source': 'website',
    });
  }
}
