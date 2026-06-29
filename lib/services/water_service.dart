import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'health_score_service.dart';

class WaterService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static String get uid => _auth.currentUser!.uid;

  static String get today =>
      DateFormat('yyyy-MM-dd').format(DateTime.now());

  static Future<void> addWater(int amount) async {
    final doc = _firestore
        .collection("users")
        .doc(uid)
        .collection("daily")
        .doc(today);

    final snapshot = await doc.get();

    int current = 0;

    if (snapshot.exists) {
      current = snapshot.data()?["water"] ?? 0;
    }

    current += amount;

    await doc.set({
      "water": current,
    }, SetOptions(merge: true));

    await HealthScoreService.saveTodayScore();
  }

  static Future<void> removeWater(int amount) async {
    final doc = _firestore
        .collection("users")
        .doc(uid)
        .collection("daily")
        .doc(today);

    final snapshot = await doc.get();

    int current = 0;

    if (snapshot.exists) {
      current = snapshot.data()?["water"] ?? 0;
    }

    current -= amount;

    if (current < 0) {
      current = 0;
    }

    await doc.set({
      "water": current,
    }, SetOptions(merge: true));

    await HealthScoreService.saveTodayScore();
  }

  static Stream<DocumentSnapshot> getTodayWater() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("daily")
        .doc(today)
        .snapshots();
  }
}