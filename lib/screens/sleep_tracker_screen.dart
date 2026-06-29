import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/sleep_service.dart';
import '../theme/app_colors.dart';

class SleepTrackerScreen extends StatelessWidget {
  const SleepTrackerScreen({super.key});

  static const double goal = 8.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("Sleep Tracker"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: SleepService.getTodaySleep(),
        builder: (context, snapshot) {
          double sleep = 0;

          if (snapshot.hasData && snapshot.data!.exists) {
            final data =
            snapshot.data!.data() as Map<String, dynamic>;

            sleep = (data["sleep"] ?? 0).toDouble();
          }

          double progress = sleep / goal;

          if (progress > 1) {
            progress = 1;
          }

          return Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(24),
                  ),

                  child: Column(
                    children: [

                      const Icon(
                        Icons.bedtime,
                        size: 70,
                        color: Colors.indigo,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        "${sleep.toStringAsFixed(1)} Hours",
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Goal: 8 Hours",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 20),

                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "${(progress * 100).toStringAsFixed(0)}%",
                        style: const TextStyle(
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {

                          double value = sleep - 0.5;

                          if (value < 0) value = 0;

                          await SleepService.saveSleep(value);
                        },
                        icon: const Icon(Icons.remove),
                        label: const Text("-0.5 hr"),
                      ),
                    ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {

                          await SleepService.saveSleep(
                            sleep + 0.5,
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text("+0.5 hr"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                const Text(
                  "Adults should aim for around 7–9 hours of sleep each night.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}