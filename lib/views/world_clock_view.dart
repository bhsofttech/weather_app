import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:weather/services/world_clock_controller.dart';
import 'package:weather/utils/app_colors.dart';
import '../services/world_cities.dart';

class WorldClockView extends GetView<WorldClockController> {
  const WorldClockView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(WorldClockController());

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'WORLD CLOCK',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: CupertinoSearchTextField(
              backgroundColor: AppColors.surfaceCards,
              itemColor: AppColors.hintText,
              placeholder: 'Search cities...',
              placeholderStyle: const TextStyle(color: AppColors.hintText),
              style: const TextStyle(color: AppColors.primaryText),
              onChanged: controller.onSearchChanged,
            ),
          ),
        ),
      ),
      body: Obx(() {
        final locations = controller.filteredLocations;

        if (locations.isEmpty) {
          return const Center(child: Text("No cities found"));
        }

        return ListView.separated(
          itemCount: locations.length,
          separatorBuilder: (context, index) => const Divider(height: 1, indent: 16),
          itemBuilder: (context, index) {
            final cityName = locations[index];
            final timeZoneId = worldCities[cityName] ?? '';
            
            final parts = timeZoneId.split('/');
            final region = parts.isNotEmpty ? parts.first.replaceAll('_', ' ') : '';
            final isFavorite = controller.favoriteCities.contains(cityName);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: isFavorite ? "Remove from Favorites" : "Add to Favorites",
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.redAccent : AppColors.textSecondary,
                            size: 28,
                          ),
                          onPressed: () => controller.toggleFavorite(cityName),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cityName,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (region.isNotEmpty)
                                Text(
                                  region,
                                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(() {
                    final localTime = controller.getLocalTime(cityName);
                    
                    final timeString = DateFormat('h:mm:ss').format(localTime);
                    final amPm = DateFormat('a').format(localTime);
                    final dateString = DateFormat('EEE, MMM d').format(localTime);
                    
                    // Determine if it's tomorrow or yesterday relative to the device time
                    final deviceTime = controller.currentTime.value;
                    String dayOffset = "";
                    if (localTime.day > deviceTime.day || (localTime.month > deviceTime.month)) {
                      dayOffset = " (Tomorrow)";
                    } else if (localTime.day < deviceTime.day || (localTime.month < deviceTime.month)) {
                      dayOffset = " (Yesterday)";
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              timeString,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                color: AppColors.textPrimary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              amPm,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        Text(
                          "$dateString$dayOffset",
                          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
