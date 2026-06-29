import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  final String id;
  final String name;
  final String dosage;
  final String time;
  final String frequency;
  final bool taken;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.frequency,
    required this.taken,
  });

  factory Medication.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return Medication(
      id: id,
      name: map["name"] ?? "",
      dosage: map["dosage"] ?? "",
      time: map["time"] ?? "",
      frequency: map["frequency"] ?? "",
      taken: map["taken"] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "dosage": dosage,
      "time": time,
      "frequency": frequency,
      "taken": taken,
      "createdAt": FieldValue.serverTimestamp(),
    };
  }
}