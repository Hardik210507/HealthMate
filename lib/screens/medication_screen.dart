import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../theme/app_colors.dart';
import 'add_medication_screen.dart';

class MedicationScreen extends StatelessWidget {
  const MedicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Medication Tracker"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddMedicationScreen(),
            ),
          );
        },
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: MedicationService.getMedications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          final takenCount = docs.where((doc) {
            final data =
            doc.data() as Map<String, dynamic>;
            return data["taken"] == true;
          }).length;

          final progress = docs.isEmpty
              ? 0.0
              : takenCount / docs.length;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius:
                    BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Progress",
                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 15),

                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "$takenCount of ${docs.length} medications taken",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Your Medications",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Expanded(
                  child: docs.isEmpty
                      ? const Center(
                    child: Text(
                      "No medications added yet.",
                    ),
                  )
                      : ListView.builder(
                    itemCount: docs.length,
                    itemBuilder:
                        (context, index) {
                      final doc = docs[index];

                      final data = doc.data()
                      as Map<String, dynamic>;

                      return _medCard(
                        context: context,
                        id: doc.id,
                        name:
                        data["name"] ?? "",
                        dosage:
                        data["dosage"] ?? "",
                        time:
                        data["time"] ?? "",
                        frequency:
                        data["frequency"] ??
                            "",
                        taken:
                        data["taken"] ??
                            false,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _medCard({
    required BuildContext context,
    required String id,
    required String name,
    required String dosage,
    required String time,
    required String frequency,
    required bool taken,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Checkbox(
            value: taken,
            onChanged: (value) async {
              await MedicationService.markAsTaken(
                id,
                value ?? false,
              );
            },
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                Text(dosage),

                Text(
                  frequency,
                  style: const TextStyle(
                    color:
                    AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                taken ? "Taken" : "Pending",
                style: TextStyle(
                  color: taken
                      ? Colors.green
                      : Colors.orange,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit,
                      color: Colors.blue,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddMedicationScreen(
                                id: id,
                                name: name,
                                dosage: dosage,
                                time: time,
                                frequency:
                                frequency,
                              ),
                        ),
                      );
                    },
                  ),

                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () async {
                      await MedicationService
                          .deleteMedication(
                          id);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}