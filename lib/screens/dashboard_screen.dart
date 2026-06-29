import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:healthmate/screens/profile_screen.dart';

import 'analytics_screen.dart';
import 'symptom_checker_screen.dart';
import 'medication_screen.dart';
import 'ai_chat_screen.dart';
import 'insights_screen.dart';
import 'water_tracker_screen.dart';
import 'sleep_tracker_screen.dart';

import '../services/medication_service.dart';
import '../theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  String userName = "Loading...";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (doc.exists) {
        setState(() {
          userName = doc["name"] ?? "User";
        });
      }
    } catch (e) {
      setState(() {
        userName = "User";
      });
    }
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: openProfile,
          )
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              const Text(
                "Good Morning 👋",
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                userName,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              _buildAdherenceCard(),

              const SizedBox(height: 30),

              const Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.6,
                children: [
                  _action("Symptom Checker", Icons.health_and_safety,
                      const SymptomCheckerScreen()),
                  _action("Medications", Icons.medication,
                      const MedicationScreen()),
                  _action("AI Chat", Icons.smart_toy,
                      const AIChatScreen()),
                  _action("Insights", Icons.bar_chart,
                      const InsightsScreen()),
                  _action("Water", Icons.water_drop,
                      const WaterTrackerScreen()),
                  _action("Sleep", Icons.bedtime,
                      const SleepTrackerScreen()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdherenceCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AnalyticsScreen(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: MedicationService.getMedications(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final docs = snapshot.data!.docs;

            final total = docs.length;

            final taken = docs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return data["taken"] == true;
            }).length;

            final score =
            total == 0 ? 100 : ((taken / total) * 100).round();

            return Row(
              children: [
                Text(
                  "$score%",
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.favorite,
                  color: AppColors.primary,
                  size: 40,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _action(String title, IconData icon, Widget screen) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 40),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }
}