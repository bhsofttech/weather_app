import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather/services/timer_controller.dart';
import 'package:weather/services/update_controller.dart';
import 'package:weather/services/world_clock_controller.dart';
import '../viewmodels/home_viewmodel.dart';
import 'city_list_view.dart';
import 'tools_view.dart';
import 'world_country_list_view.dart';
import 'weather_converter_dashboard_view.dart';
import '../utils/app_colors.dart';

class HomeView extends StatefulWidget {
  HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final HomeViewModel homeViewModel = Get.put(HomeViewModel());
  final UpdateController updateController = Get.put(UpdateController());
  final WorldClockController worldClockController = Get.put(
    WorldClockController(),
  );
  final TimerController timerController = Get.put(TimerController());

  final List<Widget> pages = [
    CityListView(),
    WorldCountryListView(),
    const WeatherConverterDashboardView(),
    const ToolsView(),
    const Center(child: Text('Settings', style: TextStyle(fontSize: 24))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: Obx(() => pages[homeViewModel.currentIndex.value]),
      bottomNavigationBar: SafeArea(
        child: Obx(
          () => Container(
            margin: const EdgeInsets.only(
              left: 12,
              right: 12,
              bottom: 4,
              top: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(
                    0,
                    Icons.location_city,
                    Icons.location_city_outlined,
                    'USA',
                  ),
                  _buildNavItem(
                    1,
                    Icons.public,
                    Icons.public_outlined,
                    'World',
                  ),
                  _buildNavItem(
                    2,
                    Icons.calculate,
                    Icons.calculate_outlined,
                    'Weather\nConverters',
                  ),
                  _buildNavItem(
                    3,
                    Icons.build,
                    Icons.build_circle_outlined,
                    'Tools',
                  ),
                  _buildNavItem(
                    4,
                    Icons.settings,
                    Icons.settings_outlined,
                    'Settings',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
  ) {
    bool isSelected = homeViewModel.currentIndex.value == index;

    return GestureDetector(
      onTap: () => homeViewModel.changePage(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected
                  ? AppColors.navigationSelected
                  : AppColors.navigationUnselected,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.navigationSelected,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
