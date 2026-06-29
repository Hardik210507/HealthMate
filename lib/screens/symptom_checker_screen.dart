import 'package:flutter/material.dart';
import 'package:healthmate/screens/symptom_history_screen.dart';

import '../theme/app_colors.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() =>
      _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState
    extends State<SymptomCheckerScreen> {

  final List<String> selectedSymptoms = [];

  double severity = 5;

  String duration = "1-2 Days";

  final List<String> symptoms = [
    "Fever",
    "Headache",
    "Cough",
    "Fatigue",
    "Nausea",
    "Sore Throat",
    "Body Pain",
    "Dizziness",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Symptom Checker"),

        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const SymptomHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.health_and_safety,
                    color: AppColors.primary,
                    size: 40,
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      "Select your symptoms and get a basic health assessment.",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Select Symptoms",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: symptoms.map((symptom) {
                bool selected =
                selectedSymptoms.contains(symptom);

                return FilterChip(
                  selected: selected,
                  label: Text(symptom),

                  selectedColor:
                  AppColors.primary.withOpacity(0.3),

                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        selectedSymptoms.add(symptom);
                      } else {
                        selectedSymptoms.remove(symptom);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            const Text(
              "Severity",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            Slider(
              value: severity,
              min: 1,
              max: 10,
              divisions: 9,
              label: severity.round().toString(),

              onChanged: (value) {
                setState(() {
                  severity = value;
                });
              },
            ),

            Center(
              child: Text(
                "Severity Level: ${severity.round()}/10",
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Duration",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: duration,

              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),

              items: [
                "Today",
                "1-2 Days",
                "3-7 Days",
                "More than 1 Week",
              ]
                  .map(
                    (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ),
              )
                  .toList(),

              onChanged: (value) {
                setState(() {
                  duration = value!;
                });
              },
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),

                onPressed: () {
                  _showAssessment(context);
                },

                child: const Text(
                  "Analyze Symptoms",
                  style: TextStyle(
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

  void _showAssessment(BuildContext context) {

    String result =
        "Your symptoms may indicate a mild viral infection. Stay hydrated, get adequate rest, and monitor your condition.";

    if (selectedSymptoms.contains("Fever") &&
        selectedSymptoms.contains("Cough")) {
      result =
      "Symptoms suggest a respiratory infection. Consider consulting a healthcare professional.";
    }

    showDialog(
      context: context,

      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,

        title: const Text(
          "Assessment Result",
        ),

        content: Text(result),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
}