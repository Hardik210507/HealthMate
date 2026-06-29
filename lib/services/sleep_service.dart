import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'health_score_service.dart';

class SleepService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static String get uid => _auth.currentUser!.uid;

  static String get today =>
      DateFormat('yyyy-MM-dd').format(DateTime.now());

  static Future<void> saveSleep(double hours) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("daily")
        .doc(today)
        .set({
      "sleep": hours,
    }, SetOptions(merge: true));

    // Recalculate and save today's health score
    await HealthScoreService.saveTodayScore();
  }

  static Stream<DocumentSnapshot> getTodaySleep() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("daily")
        .doc(today)
        .snapshots();
  }
}