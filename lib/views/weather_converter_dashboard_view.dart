import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/viewmodels/weather_converter_viewmodel.dart';
import 'package:weather/views/common_converter_view.dart';
import 'package:weather/widgets/weather_converter_widgets.dart';
import 'package:weather/viewmodels/advanced_calculator_viewmodel.dart';
import 'package:weather/views/advanced_calculator_view.dart';
import 'package:weather/views/uv_index_reference_view.dart';
import 'package:weather/views/wind_direction_view.dart';
import 'package:weather/views/concentration_converter_view.dart';
import 'package:weather/services/storage_service.dart';

class WeatherConverterDashboardView extends StatelessWidget {
  const WeatherConverterDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    // We instantiate the viewmodel to access favorites and recents
    Get.put(WeatherConverterViewModel());

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Weather Converters',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(10, 12, 10, 8),
                child: Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.containerBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.0,
                    children: [
                      ConverterCard(
                        title: WeatherUnitCategory.temperature.title,
                        description: WeatherUnitCategory.temperature.description,
                        icon: Icons.thermostat,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.temperature,
                          Icons.thermostat,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.windSpeed.title,
                        description: WeatherUnitCategory.windSpeed.description,
                        icon: Icons.air,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.windSpeed,
                          Icons.air,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.pressure.title,
                        description: WeatherUnitCategory.pressure.description,
                        icon: Icons.speed,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.pressure,
                          Icons.speed,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.rainfall.title,
                        description: WeatherUnitCategory.rainfall.description,
                        icon: Icons.water_drop,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.rainfall,
                          Icons.water_drop,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.snowDepth.title,
                        description: WeatherUnitCategory.snowDepth.description,
                        icon: Icons.ac_unit,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.snowDepth,
                          Icons.ac_unit,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.visibility.title,
                        description: WeatherUnitCategory.visibility.description,
                        icon: Icons.visibility,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.visibility,
                          Icons.visibility,
                        ),
                      ),
                      // --- Phase 2 Cards ---
                      ConverterCard(
                        title: WeatherUnitCategory.humidity.title,
                        description: WeatherUnitCategory.humidity.description,
                        icon: Icons.water,
                        onTap: () => _navigateToAdvancedCalculator(
                          WeatherUnitCategory.humidity,
                          Icons.water,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.dewPoint.title,
                        description: WeatherUnitCategory.dewPoint.description,
                        icon: Icons.opacity,
                        onTap: () => _navigateToAdvancedCalculator(
                          WeatherUnitCategory.dewPoint,
                          Icons.opacity,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.heatIndex.title,
                        description: WeatherUnitCategory.heatIndex.description,
                        icon: Icons.local_fire_department,
                        onTap: () => _navigateToAdvancedCalculator(
                          WeatherUnitCategory.heatIndex,
                          Icons.local_fire_department,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.windChill.title,
                        description: WeatherUnitCategory.windChill.description,
                        icon: Icons.ac_unit_outlined,
                        onTap: () => _navigateToAdvancedCalculator(
                          WeatherUnitCategory.windChill,
                          Icons.ac_unit_outlined,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.wetBulb.title,
                        description: WeatherUnitCategory.wetBulb.description,
                        icon: Icons.device_thermostat,
                        onTap: () => _navigateToAdvancedCalculator(
                          WeatherUnitCategory.wetBulb,
                          Icons.device_thermostat,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.solarRadiation.title,
                        description: WeatherUnitCategory.solarRadiation.description,
                        icon: Icons.wb_sunny_outlined,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.solarRadiation,
                          Icons.wb_sunny_outlined,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.uvIndex.title,
                        description: WeatherUnitCategory.uvIndex.description,
                        icon: Icons.wb_sunny,
                        onTap: () => Get.to(() => const UVIndexReferenceView()),
                      ),
                      // --- Phase 3 Cards ---
                      ConverterCard(
                        title: WeatherUnitCategory.waveHeight.title,
                        description: WeatherUnitCategory.waveHeight.description,
                        icon: Icons.waves,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.waveHeight,
                          Icons.waves,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.wavePeriod.title,
                        description: WeatherUnitCategory.wavePeriod.description,
                        icon: Icons.access_time,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.wavePeriod,
                          Icons.access_time,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.waterTemperature.title,
                        description: WeatherUnitCategory.waterTemperature.description,
                        icon: Icons.pool,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.waterTemperature,
                          Icons.pool,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.waterDepth.title,
                        description: WeatherUnitCategory.waterDepth.description,
                        icon: Icons.straighten,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.waterDepth,
                          Icons.straighten,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.aviationAltitude.title,
                        description: WeatherUnitCategory.aviationAltitude.description,
                        icon: Icons.flight,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.aviationAltitude,
                          Icons.flight,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.windDirection.title,
                        description: WeatherUnitCategory.windDirection.description,
                        icon: Icons.explore,
                        onTap: () => Get.to(() => const WindDirectionView(
                              category: WeatherUnitCategory.windDirection,
                              icon: Icons.explore,
                            )),
                      ),
                      // --- Phase 4 Cards ---
                      ConverterCard(
                        title: WeatherUnitCategory.airQuality.title,
                        description: WeatherUnitCategory.airQuality.description,
                        icon: Icons.blur_on,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.airQuality,
                          Icons.blur_on,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.concentration.title,
                        description: WeatherUnitCategory.concentration.description,
                        icon: Icons.bubble_chart,
                        onTap: () {
                          // Save recent for concentration, since it doesn't use _navigateToCommonConverter
                          final storage = Get.find<StorageService>();
                          storage.addRecentConverter(WeatherUnitCategory.concentration.title);
                          Get.to(() => const ConcentrationConverterView());
                        },
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.vaporPressure.title,
                        description: WeatherUnitCategory.vaporPressure.description,
                        icon: Icons.compress,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.vaporPressure,
                          Icons.compress,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.airDensity.title,
                        description: WeatherUnitCategory.airDensity.description,
                        icon: Icons.blur_circular,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.airDensity,
                          Icons.blur_circular,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.waterVapor.title,
                        description: WeatherUnitCategory.waterVapor.description,
                        icon: Icons.cloud_outlined,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.waterVapor,
                          Icons.cloud_outlined,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.geopotentialHeight.title,
                        description: WeatherUnitCategory.geopotentialHeight.description,
                        icon: Icons.height,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.geopotentialHeight,
                          Icons.height,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.lapseRate.title,
                        description: WeatherUnitCategory.lapseRate.description,
                        icon: Icons.trending_down,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.lapseRate,
                          Icons.trending_down,
                        ),
                      ),
                      ConverterCard(
                        title: WeatherUnitCategory.verticalVelocity.title,
                        description: WeatherUnitCategory.verticalVelocity.description,
                        icon: Icons.swap_vert,
                        onTap: () => _navigateToCommonConverter(
                          WeatherUnitCategory.verticalVelocity,
                          Icons.swap_vert,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCommonConverter(WeatherUnitCategory category, IconData icon) {
    final viewModel = Get.find<WeatherConverterViewModel>();
    viewModel.setCategory(category);
    Get.to(() => CommonConverterView(
          category: category,
          icon: icon,
        ));
  }

  void _navigateToAdvancedCalculator(WeatherUnitCategory category, IconData icon) {
    // Put Advanced Calculator ViewModel when navigating to advanced ones
    final viewModel = Get.put(AdvancedCalculatorViewModel());
    viewModel.setCategory(category);
    Get.to(() => AdvancedCalculatorView(
          category: category,
          icon: icon,
        ));
  }
}
