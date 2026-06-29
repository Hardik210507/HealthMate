import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static String get uid => _auth.currentUser!.uid;

  static Future<List<double>> getLast7DaysScores() async {
    final snapshot = await _firestore
        .collection("users")
        .doc(uid)
        .collection("health_history")
        .orderBy("date", descending: true)
        .limit(7)
        .get();

    final docs = snapshot.docs.reversed.toList();

    List<double> scores = [];

    for (var doc in docs) {
      scores.add(
        (doc["score"] ?? 0).toDouble(),
      );
    }

    while (scores.length < 7) {
      scores.insert(0, 0);
    }

    return scores;
  }
}