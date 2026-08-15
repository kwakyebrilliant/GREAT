import 'package:cloud_firestore/cloud_firestore.dart';

class CollaborationService {
  CollaborationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final String _collectionName = 'collaborationInquiries';

  static final RegExp _emailPattern =
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  Future<void> submit({
    required String name,
    required String email,
    required String organisation,
    required String message,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedOrganisation = organisation.trim();
    final trimmedMessage = message.trim();

    if (trimmedName.isEmpty) {
      throw Exception('Please enter your name');
    }
    if (!_emailPattern.hasMatch(trimmedEmail)) {
      throw Exception('Please enter a valid email address');
    }
    if (trimmedMessage.isEmpty) {
      throw Exception('Please tell us about your collaboration interest');
    }

    await _firestore.collection(_collectionName).add({
      'name': trimmedName,
      'email': trimmedEmail,
      'organisation': trimmedOrganisation,
      'message': trimmedMessage,
      'submittedAt': FieldValue.serverTimestamp(),
      'status': 'new',
    });
  }
}
