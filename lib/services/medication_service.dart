import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'health_score_service.dart';
class MedicationService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static String get uid => _auth.currentUser!.uid;

  static Future<void> addMedication({
    required String name,
    required String dosage,
    required String time,
    required String frequency,
  }) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .add({
      "name": name,
      "dosage": dosage,
      "time": time,
      "frequency": frequency,
      "taken": false,
      "createdAt": FieldValue.serverTimestamp(),
    });
    await HealthScoreService.saveTodayScore();
  }

  static Stream<QuerySnapshot> getMedications() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  static Future<void> deleteMedication(String id) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .doc(id)
        .delete();

    await HealthScoreService.saveTodayScore();
  }

  static Future<void> markAsTaken(
      String id,
      bool taken,
      ) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .doc(id)
        .update({
      "taken": taken,
    });

    await HealthScoreService.saveTodayScore();
  }

  static Future<void> updateMedication({
    required String id,
    required String name,
    required String dosage,
    required String time,
    required String frequency,
  }) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .doc(id)
        .update({
      "name": name,
      "dosage": dosage,
      "time": time,
      "frequency": frequency,
    });
  }
}