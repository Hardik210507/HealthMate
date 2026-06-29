import 'package:cloud_firestore/cloud_firestore.dart';

import 'medication_service.dart';
import 'sleep_service.dart';
import 'water_service.dart';

class HealthScoreService {
  static Future<int> calculateScore() async {
    // ---------------- Medication Score ----------------
    final meds = await MedicationService.getMedications().first;

    final total = meds.docs.length;

    final taken = meds.docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data["taken"] == true;
    }).length;

    double medicationScore = 0;

    if (total > 0) {
      medicationScore = taken / total;
    }

    // ---------------- Water Score ----------------
    final waterDoc = await WaterService.getTodayWater().first;

    int water = 0;

    if (waterDoc.exists) {
      final data = waterDoc.data() as Map<String, dynamic>;
      water = data["water"] ?? 0;
    }

    double waterScore = water / 2500;

    if (waterScore > 1) {
      waterScore = 1;
    }

    // ---------------- Sleep Score ----------------
    final sleepDoc = await SleepService.getTodaySleep().first;

    double sleep = 0;

    if (sleepDoc.exists) {
      final data = sleepDoc.data() as Map<String, dynamic>;
      sleep = (data["sleep"] ?? 0).toDouble();
    }

    double sleepScore = sleep / 8;

    if (sleepScore > 1) {
      sleepScore = 1;
    }

    // ---------------- Final Health Score ----------------
    const medicationWeight = 0.50;
    const waterWeight = 0.25;
    const sleepWeight = 0.25;

    final score =
        (medicationScore * medicationWeight) +
            (waterScore * waterWeight) +
            (sleepScore * sleepWeight);

    return (score * 100).round();
  }

  static Future<void> saveTodayScore() async {
    final score = await calculateScore();

    await FirebaseFirestore.instance
        .collection("users")
        .doc(MedicationService.uid)
        .collection("history")
        .doc(WaterService.today)
        .set({
      "score": score,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }
}