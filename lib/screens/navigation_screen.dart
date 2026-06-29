import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'medication_screen.dart';
import 'ai_chat_screen.dart';
import 'insights_screen.dart';
import 'profile_screen.dart';

import '../theme/app_colors.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() =>
      _NavigationScreenState();
}

class _NavigationScreenState
    extends State<NavigationScreen> {

  int currentIndex = 0;

  final List<Widget> screens = const [
    DashboardScreen(),
    MedicationScreen(),
    AIChatScreen(),
    InsightsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: screens[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        backgroundColor: AppColors.card,

        selectedItemColor: AppColors.primary,

        unselectedItemColor:
        AppColors.textSecondary,

        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Meds",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: "AI",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Insights",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}