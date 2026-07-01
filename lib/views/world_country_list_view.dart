import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../viewmodels/country_viewmodel.dart';
import '../utils/app_colors.dart';
import 'city_list_view.dart';

class WorldCountryListView extends StatelessWidget {
  WorldCountryListView({super.key});
  // We'll use the World list URL
  final String listUrl = 'https://weather.metoffice.gov.uk/world/list';

  @override
  Widget build(BuildContext context) {
    // Initialize the CountryViewModel
    final CountryViewModel countryViewModel = Get.put(CountryViewModel());

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'World Countries',
          style: TextStyle(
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
                labelText: 'Search Country',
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
                  color: AppColors.textSecondary,
                ),
              ),
              onChanged: (value) => countryViewModel.searchCountries(value),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (countryViewModel.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              } else if (countryViewModel.errorMessage.isNotEmpty) {
                return Center(child: Text(countryViewModel.errorMessage.value));
              } else if (countryViewModel.countries.isEmpty) {
                return const Center(child: Text('No countries found.'));
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  itemCount: countryViewModel.countries.length,
                  itemBuilder: (context, index) {
                    final country = countryViewModel.countries[index];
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
                          country.name,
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
                          // The URL parsed from the href e.g. "afghanistan"
                          // Construct the full URL to the country's city list
                          String fullUrl =
                              'https://weather.metoffice.gov.uk/world/${country.url}/list';
                          Get.to(
                            () => CityListView(
                              title: '${country.name} Cities',
                              listUrl: fullUrl,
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
