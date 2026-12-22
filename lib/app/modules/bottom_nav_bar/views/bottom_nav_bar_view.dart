import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:higrow/app/constants/app_colors.dart';
import 'package:higrow/app/modules/dashboard/views/dashboard_view.dart';
import 'package:higrow/app/modules/history/views/history_view.dart';
import 'package:higrow/app/modules/profile/views/profile_view.dart';
import 'package:higrow/app/modules/usage_guide/views/usage_guide_view.dart';

import '../controllers/bottom_nav_bar_controller.dart';

class BottomNavBarView extends GetView<BottomNavBarController> {
  const BottomNavBarView({super.key});

  static const List<Widget> _screens = [
    DashboardView(),
    HistoryView(),
    UsageGuideView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        // IndexedStack keeps each tab's state (scroll position, search text)
        // when switching tabs.
        body: SafeArea(
          child: IndexedStack(
            index: controller.selectedIndex.value,
            children: _screens,
          ),
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.yellow,
            currentIndex: controller.selectedIndex.value,
            onTap: controller.changeTab,
            selectedItemColor: AppColors.white,
            unselectedItemColor: AppColors.black,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.straighten),
                label: 'Measure',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book),
                label: 'Usage Guide',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
