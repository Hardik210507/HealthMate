import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../services/sleep_service.dart';
import '../services/water_service.dart';
import '../theme/app_colors.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Health Analytics"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: MedicationService.getMedications(),
        builder: (context, medSnapshot) {
          if (medSnapshot.hasError) {
            return const Center(
              child: Text("Error loading data",
                  style: TextStyle(color: Colors.white)),
            );
          }

          if (!medSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final meds = medSnapshot.data!.docs;

          final total = meds.length;

          final taken = meds.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data["taken"] == true;
          }).length;

          final medicationPercent =
          total == 0 ? 0 : ((taken / total) * 100).round();

          return StreamBuilder<DocumentSnapshot>(
            stream: WaterService.getTodayWater(),
            builder: (context, waterSnapshot) {
              int water = 0;

              if (waterSnapshot.hasData && waterSnapshot.data!.exists) {
                final data =
                waterSnapshot.data!.data() as Map<String, dynamic>;
                water = data["water"] ?? 0;
              }

              return StreamBuilder<DocumentSnapshot>(
                stream: SleepService.getTodaySleep(),
                builder: (context, sleepSnapshot) {
                  double sleep = 0;

                  if (sleepSnapshot.hasData && sleepSnapshot.data!.exists) {
                    final data =
                    sleepSnapshot.data!.data() as Map<String, dynamic>;
                    sleep = (data["sleep"] ?? 0).toDouble();
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Weekly Health Score",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Container(
                          height: 250,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 12,
                                spreadRadius: 1,
                              )
                            ],
                          ),
                          child: LineChart(
                            LineChartData(
                              gridData: FlGridData(show: false),
                              titlesData: FlTitlesData(show: false),
                              borderData: FlBorderData(show: false),

                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: AppColors.primary,
                                  barWidth: 3,
                                  dotData: FlDotData(show: true),
                                  spots: [
                                    FlSpot(0, 60),
                                    FlSpot(
                                        1, medicationPercent.toDouble()),
                                    FlSpot(2, water.toDouble()),
                                    FlSpot(3, sleep),
                                    FlSpot(4, 80),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        _buildStatCard(
                          "Medication Adherence",
                          "$medicationPercent%",
                          Icons.medication,
                          AppColors.primary,
                        ),

                        _buildStatCard(
                          "Water Intake",
                          "$water ml",
                          Icons.water_drop,
                          AppColors.accent,
                        ),

                        _buildStatCard(
                          "Sleep",
                          "$sleep hrs",
                          Icons.bedtime,
                          AppColors.accent,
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

  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}