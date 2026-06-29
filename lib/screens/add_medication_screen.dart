import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../theme/app_colors.dart';

class AddMedicationScreen extends StatefulWidget {
  final String? id;
  final String? name;
  final String? dosage;
  final String? time;
  final String? frequency;

  const AddMedicationScreen({
    super.key,
    this.id,
    this.name,
    this.dosage,
    this.time,
    this.frequency,
  });

  @override
  State<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState
    extends State<AddMedicationScreen> {
  final medicineController = TextEditingController();
  final dosageController = TextEditingController();

  TimeOfDay selectedTime = TimeOfDay.now();

  String frequency = "Daily";

  @override
  void initState() {
    super.initState();

    if (widget.id != null) {
      medicineController.text = widget.name!;
      dosageController.text = widget.dosage!;
      frequency = widget.frequency!;

      try {
        final time = widget.time!;
        final parts = time.split(" ");

        final hm = parts[0].split(":");
        int hour = int.parse(hm[0]);
        int minute = int.parse(hm[1]);

        if (parts[1] == "PM" && hour != 12) {
          hour += 12;
        }

        if (parts[1] == "AM" && hour == 12) {
          hour = 0;
        }

        selectedTime = TimeOfDay(
          hour: hour,
          minute: minute,
        );
      } catch (_) {}
    }
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  @override
  void dispose() {
    medicineController.dispose();
    dosageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: Text(
          widget.id == null
              ? "Add Medication"
              : "Edit Medication",
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Medicine Name",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: medicineController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.card,
                hintText: "Paracetamol",
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Dosage",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: dosageController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.card,
                hintText: "500mg",
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Time",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            InkWell(
              onTap: pickTime,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius:
                  BorderRadius.circular(16),
                ),
                child: Text(
                  selectedTime.format(context),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Frequency",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: frequency,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "Daily",
                  child: Text("Daily"),
                ),
                DropdownMenuItem(
                  value: "Weekly",
                  child: Text("Weekly"),
                ),
                DropdownMenuItem(
                  value: "Monthly",
                  child: Text("Monthly"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  frequency = value!;
                });
              },
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  AppColors.primary,
                ),
                onPressed: () async {
                  if (medicineController.text
                      .trim()
                      .isEmpty ||
                      dosageController.text
                          .trim()
                          .isEmpty) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please fill all fields",
                        ),
                      ),
                    );
                    return;
                  }

                  try {
                    if (widget.id == null) {
                      await MedicationService
                          .addMedication(
                        name: medicineController.text
                            .trim(),
                        dosage: dosageController.text
                            .trim(),
                        time:
                        selectedTime.format(context),
                        frequency: frequency,
                      );
                    } else {
                      await MedicationService
                          .updateMedication(
                        id: widget.id!,
                        name: medicineController.text
                            .trim(),
                        dosage: dosageController.text
                            .trim(),
                        time:
                        selectedTime.format(context),
                        frequency: frequency,
                      );
                    }

                    if (!mounted) return;

                    Navigator.pop(context, true);
                  } catch (e) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                      ),
                    );
                  }
                },
                child: Text(
                  widget.id == null
                      ? "Save Medication"
                      : "Update Medication",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}