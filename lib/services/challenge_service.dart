import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeService {
  ChallengeService(this.uid);
  final String uid;
  final _db = FirebaseFirestore.instance;

  // The shared challenge everyone reads.
  Stream<DocumentSnapshot<Map<String, dynamic>>> challenge() =>
      _db.doc('challenges/today').snapshots();

  // Only this learner's progress. A missing document means not completed yet.
  Stream<DocumentSnapshot<Map<String, dynamic>>> progress() =>
      _db.doc('users/$uid/progress/today').snapshots();
}
