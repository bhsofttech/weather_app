import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../viewmodels/city_viewmodel.dart';
import '../utils/app_colors.dart';
import 'weather_detail_view.dart';

class CityListView extends StatelessWidget {
  final String listUrl;
  final String title;

  CityListView({
    super.key,
    this.listUrl =
        'https://weather.metoffice.gov.uk/world/united_states_of_america/list',
    this.title = 'US Cities Weather',
  });

  @override
  Widget build(BuildContext context) {
    final CityViewModel cityViewModel = Get.put(
      CityViewModel(listUrl: listUrl),
      tag: listUrl,
    );

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              style: const TextStyle(color: AppColors.primaryText),
              cursorColor: AppColors.primaryAccent,
              decoration: InputDecoration(
                labelStyle: const TextStyle(color: AppColors.hintText),
                hintStyle: const TextStyle(color: AppColors.hintText),
                labelText: 'Search City',
                filled: true,
                fillColor: AppColors.surfaceCards,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primaryAccent, width: 1.5),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.hintText,
                ),
              ),
              onChanged: (value) => cityViewModel.searchCities(value),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (cityViewModel.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              } else if (cityViewModel.errorMessage.isNotEmpty) {
                return Center(child: Text(cityViewModel.errorMessage.value));
              } else if (cityViewModel.cities.isEmpty) {
                return const Center(child: Text('No cities found.'));
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  itemCount: cityViewModel.cities.length,
                  itemBuilder: (context, index) {
                    final city = cityViewModel.cities[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.grey.withOpacity(0.2),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        title: Text(
                          city.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          Get.to(
                            () => WeatherDetailView(
                              cityName: city.name,
                              cityUrl: city.url,
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              }
            }),
          ),
        ],
      ),
    );
  }
}
