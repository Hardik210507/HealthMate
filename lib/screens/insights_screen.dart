import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../services/sleep_service.dart';
import '../services/water_service.dart';
import '../theme/app_colors.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Health Insights"),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: WaterService.getTodayWater(),
        builder: (context, waterSnapshot) {
          return StreamBuilder<DocumentSnapshot>(
            stream: SleepService.getTodaySleep(),
            builder: (context, sleepSnapshot) {
              return StreamBuilder<QuerySnapshot>(
                stream: MedicationService.getMedications(),
                builder: (context, medSnapshot) {
                  if (medSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  int water = 0;
                  double sleep = 0;

                  if (waterSnapshot.hasData &&
                      waterSnapshot.data!.exists) {
                    final data = waterSnapshot.data!.data()
                    as Map<String, dynamic>;

                    water = data["water"] ?? 0;
                  }

                  if (sleepSnapshot.hasData &&
                      sleepSnapshot.data!.exists) {
                    final data = sleepSnapshot.data!.data()
                    as Map<String, dynamic>;

                    sleep = (data["sleep"] ?? 0).toDouble();
                  }

                  final docs = medSnapshot.data?.docs ?? [];

                  final total = docs.length;

                  final taken = docs.where((doc) {
                    final data =
                    doc.data() as Map<String, dynamic>;
                    return data["taken"] == true;
                  }).length;

                  double waterPercent = (water / 2500) * 100;
                  if (waterPercent > 100) waterPercent = 100;

                  double sleepPercent = (sleep / 8) * 100;
                  if (sleepPercent > 100) sleepPercent = 100;

                  double medicationPercent =
                  total == 0 ? 100 : (taken / total) * 100;

                  final score = ((waterPercent +
                      sleepPercent +
                      medicationPercent) /
                      3)
                      .round();

                  List<String> tips = [];

                  if (water < 2500) {
                    tips.add(
                        "💧 Drink ${2500 - water} mL more water today.");
                  }

                  if (sleep < 8) {
                    tips.add(
                        "😴 Sleep ${(8 - sleep).toStringAsFixed(1)} more hour(s).");
                  }

                  if (taken < total) {
                    tips.add(
                        "💊 Don't forget today's medications.");
                  }

                  if (tips.isEmpty) {
                    tips.add(
                        "🎉 Excellent! You're meeting all today's health goals.");
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius:
                            BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "Overall Health Score",
                                style: TextStyle(
                                  color:
                                  AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "$score%",
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight:
                                  FontWeight.bold,
                                  color: score >= 80
                                      ? Colors.green
                                      : score >= 50
                                      ? Colors.orange
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          "Today's Progress",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _metricCard(
                          "Water Intake",
                          "${(water / 1000).toStringAsFixed(1)}L / 2.5L",
                          Icons.water_drop,
                        ),

                        const SizedBox(height: 15),

                        _metricCard(
                          "Sleep",
                          "${sleep.toStringAsFixed(1)} / 8 Hours",
                          Icons.bedtime,
                        ),

                        const SizedBox(height: 15),

                        _metricCard(
                          "Medication",
                          "$taken / $total Taken",
                          Icons.medication,
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          "Health Recommendations",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        ...tips.map(
                              (tip) => Padding(
                            padding:
                            const EdgeInsets.only(bottom: 10),
                            child: _tipCard(tip),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _metricCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
            AppColors.primary.withOpacity(0.2),
            child: Icon(
              icon,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text),
    );
  }
}