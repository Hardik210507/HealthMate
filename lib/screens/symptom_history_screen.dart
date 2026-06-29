import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SymptomHistoryScreen extends StatelessWidget {
  const SymptomHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("Symptom History"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          _historyCard(
            date: "25 June 2026",
            symptoms: "Fever, Cough, Fatigue",
            severity: "7/10",
            result:
            "Possible respiratory infection",
          ),

          _historyCard(
            date: "22 June 2026",
            symptoms: "Headache, Dizziness",
            severity: "5/10",
            result:
            "Possible dehydration",
          ),

          _historyCard(
            date: "18 June 2026",
            symptoms: "Sore Throat",
            severity: "3/10",
            result:
            "Mild viral infection",
          ),
        ],
      ),
    );
  }

  Widget _historyCard({
    required String date,
    required String symptoms,
    required String severity,
    required String result,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(
            date,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 12),

          Text("Symptoms: $symptoms"),

          const SizedBox(height: 8),

          Text("Severity: $severity"),

          const SizedBox(height: 8),

          Text(
            "Assessment: $result",
            style: const TextStyle(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}