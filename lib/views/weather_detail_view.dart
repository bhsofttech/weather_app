import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/weather_detail_model.dart';
import '../viewmodels/weather_detail_viewmodel.dart';
import '../utils/app_colors.dart';
import 'package:intl/intl.dart';

class WeatherDetailView extends StatelessWidget {
  final String cityName;
  final String cityUrl;

  const WeatherDetailView({
    super.key,
    required this.cityName,
    required this.cityUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize the ViewModel with the cityUrl
    final WeatherDetailViewModel viewModel = Get.put(
      WeatherDetailViewModel(cityUrl: cityUrl),
      tag: cityUrl, // using tag to allow multiple instances if needed
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          cityName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: Obx(() {
        if (viewModel.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        } else if (viewModel.errorMessage.isNotEmpty) {
          return Center(child: Text(viewModel.errorMessage.value, style: const TextStyle(color: AppColors.textPrimary)));
        } else if (viewModel.weatherDetail.value == null) {
          return const Center(child: Text('No details found.', style: TextStyle(color: AppColors.textPrimary)));
        } else {
          final detail = viewModel.weatherDetail.value!;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 12.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: _buildNextHour(detail.nextHour),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '7-Day Forecast',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  _buildDailyForecast(detail.dailyForecasts),
                  const SizedBox(height: 12),
                  const Text(
                    'Daily Overview',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  _buildDailyOverview(detail.dailyOverview),
                  const SizedBox(height: 12),
                  const Text(
                    'Hourly Forecast',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  _buildHourlyForecast(detail.hourlyForecasts),
                ],
              ),
            ),
          );
        }
      }),
    );
  }

  Widget _buildNextHour(NextHourWeather? nextHour) {
    if (nextHour == null) return const SizedBox();
    return _themedCard(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NEXT HOUR',
              style: TextStyle(
                color: AppColors.hintText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              nextHour.temperature,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 33,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              nextHour.condition,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildInfoChip(Icons.thermostat, nextHour.feelsLike),
                _buildInfoChip(Icons.water_drop, nextHour.rainChance),
                _buildInfoChip(Icons.air, nextHour.windInfo),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.secondaryText, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: AppColors.primaryText, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyForecast(List<DayForecast> daily) {
    if (daily.isEmpty) return const Text('No daily data available.', style: TextStyle(color: AppColors.textPrimary));
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: daily.length,
        itemBuilder: (context, index) {
          final day = daily[index];
          return Container(
            margin: const EdgeInsets.only(right: 6),
            child: _themedCard(
              child: Container(
                width: 80,
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      day.dateStr,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Icon(
                      Icons.wb_sunny,
                      color: AppColors.sunny,
                      size: 24,
                    ), // Placeholder icon
                    const SizedBox(height: 6),
                    Text(
                      day.maxTemp,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      day.minTemp,
                      style: const TextStyle(
                        color: AppColors.hintText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHourlyForecast(Map<String, List<HourlyForecast>> hourlyMap) {
    if (hourlyMap.isEmpty) return const Text('No hourly data available.', style: TextStyle(color: AppColors.textPrimary));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: hourlyMap.entries.map((entry) {
        final date = entry.key;
        final list = entry.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Text(
                _formatDate(date),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final hour = list[index];
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 6, bottom: 4, top: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCards,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          hour.time,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hour.temperature,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.water_drop,
                              size: 10,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              hour.rainChance,
                              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.air, size: 10, color: AppColors.textSecondary),
                            const SizedBox(width: 2),
                            Text(
                              hour.windSpeed,
                              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildDailyOverview(DailyOverview? overview) {
    if (overview == null) return const Text('No daily overview available.', style: TextStyle(color: AppColors.textPrimary));

    Widget buildRow(Widget card1, Widget card2) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: card1),
            const SizedBox(width: 8),
            Expanded(child: card2),
          ],
        ),
      );
    }

    return Column(
      children: [
        buildRow(
          _buildOverviewCard(
            'Wind',
            overview.windGust,
            '',
            'DAILY HIGHEST GUST',
            '',
          ),
          _buildOverviewCard(
            'Feels like',
            overview.feelsLikeHigh,
            overview.feelsLikeLow,
            'DAILY HIGH',
            'DAILY LOW',
          ),
        ),
        const SizedBox(height: 8),
        buildRow(
          _buildOverviewCard('Next rain', overview.nextRainMessage, '', '', ''),
          _buildOverviewCard(
            'Humidity',
            overview.humidityHigh,
            overview.humidityLow,
            'DAILY HIGH',
            'DAILY LOW',
          ),
        ),
        const SizedBox(height: 8),
        buildRow(
          _buildOverviewCard(
            'UV',
            overview.uvLevel,
            '',
            'DAILY HIGHEST LEVEL',
            '',
            descHigh: overview.uvMessage,
          ),
          _buildOverviewCard(
            'Visibility',
            overview.visibilityHighKm,
            overview.visibilityLowKm,
            'DAILY HIGH',
            'DAILY LOW',
            descHigh: overview.visibilityHighDesc,
            descLow: overview.visibilityLowDesc,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard(
    String title,
    String valHigh,
    String valLow,
    String lblHigh,
    String lblLow, {
    String descHigh = '',
    String descLow = '',
  }) {
    return _themedCard(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const Icon(
                  Icons.info_outline,
                  color: AppColors.hintText,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (lblHigh.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      lblHigh,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (lblLow.isNotEmpty)
                    Expanded(
                      child: Text(
                        lblLow,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        valHigh,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (descHigh.isNotEmpty)
                        Text(
                          descHigh,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                if (valLow.isNotEmpty || descLow.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          valLow,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (descLow.isNotEmpty)
                          Text(
                            descLow,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _themedCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCards,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  String _formatDate(String dateStr) {
    try {
      final DateTime dt = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(dt);
    } catch (e) {
      return dateStr;
    }
  }
}


