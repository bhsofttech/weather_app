import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/viewmodels/advanced_calculator_viewmodel.dart';
import 'package:weather/widgets/formula_info_card.dart';
import 'package:weather/widgets/weather_converter_widgets.dart';

class AdvancedCalculatorView extends StatelessWidget {
  final WeatherUnitCategory category;
  final IconData icon;

  const AdvancedCalculatorView({
    super.key,
    required this.category,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // We register the viewmodel uniquely or globally
    // Since GetX is used, we can just put it if it's not there, 
    // but the dashboard should already ensure the state is loaded.
    final viewModel = Get.find<AdvancedCalculatorViewModel>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          category.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                viewModel.isFavorite.value ? Icons.star : Icons.star_border,
                color: viewModel.isFavorite.value ? Colors.amber : AppColors.textPrimary,
              ),
              onPressed: viewModel.toggleFavorite,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Section
              Center(
                child: Column(
                  children: [
                    Icon(icon, size: 64, color: AppColors.primaryBlue),
                    const SizedBox(height: 16),
                    Text(
                      category.description,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Inputs Section
              _buildInputsSection(viewModel),

              const SizedBox(height: 32),

              // Result Section
              const Text(
                'Result',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              if (category == WeatherUnitCategory.humidity) ...[
                Obx(
                  () => ConverterDropdown(
                    selectedUnit: viewModel.resultUnit.value,
                    items: category.units,
                    onChanged: (unit) {
                      if (unit != null) viewModel.changeResultUnit(unit);
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              Obx(
                () => ResultCard(
                  value: viewModel.resultValue.value,
                  symbol: viewModel.resultUnit.value.symbol,
                ),
              ),
              
              Obx(() {
                if (viewModel.additionalInfo1.value.isNotEmpty || viewModel.additionalInfo2.value.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.containerBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (viewModel.additionalInfo1.value.isNotEmpty)
                            Text(
                              viewModel.additionalInfo1.value,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          if (viewModel.additionalInfo1.value.isNotEmpty && viewModel.additionalInfo2.value.isNotEmpty)
                            const SizedBox(height: 8),
                          if (viewModel.additionalInfo2.value.isNotEmpty)
                            Text(
                              viewModel.additionalInfo2.value,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),

              const SizedBox(height: 24),
              
              // Copy Button
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final text = '${viewModel.resultValue.value} ${viewModel.resultUnit.value.symbol}';
                    Clipboard.setData(ClipboardData(text: text));
                    Get.snackbar(
                      'Copied',
                      'Result copied to clipboard',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.surfaceCards,
                      colorText: AppColors.primaryText,
                      margin: const EdgeInsets.all(16),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy Result'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryAccent,
                    side: const BorderSide(color: AppColors.primaryAccent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Formula Information
              _buildFormulaInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputsSection(AdvancedCalculatorViewModel viewModel) {
    String primaryLabel = 'Temperature';
    List<WeatherUnit> primaryUnits = WeatherUnitCategory.temperature.units;
    bool primaryAllowNegative = true;

    String secondaryLabel = 'Relative Humidity';
    List<WeatherUnit> secondaryUnits = [WeatherUnit.relativeHumidity];
    bool secondaryAllowNegative = false;
    
    if (category == WeatherUnitCategory.windChill) {
      secondaryLabel = 'Wind Speed';
      secondaryUnits = WeatherUnitCategory.windSpeed.units;
    } else if (category == WeatherUnitCategory.humidity) {
      primaryLabel = 'Input Humidity';
      primaryUnits = WeatherUnitCategory.humidity.units;
      primaryAllowNegative = false;
      
      secondaryLabel = 'Temperature';
      secondaryUnits = WeatherUnitCategory.temperature.units;
      secondaryAllowNegative = true;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Primary Input
        Text(
          primaryLabel,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => ConverterDropdown(
            selectedUnit: viewModel.primaryUnit.value,
            items: primaryUnits,
            onChanged: (unit) {
              if (unit != null) viewModel.changePrimaryUnit(unit);
            },
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => ValueInputField(
            value: viewModel.primaryInputValue.value,
            onChanged: viewModel.onPrimaryInputChanged,
            onClear: () {
              viewModel.primaryInputValue.value = '';
              viewModel.onPrimaryInputChanged('');
            },
            allowNegative: primaryAllowNegative,
          ),
        ),
        const SizedBox(height: 24),

        // Secondary Input
        Text(
          secondaryLabel,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => ConverterDropdown(
            selectedUnit: viewModel.secondaryUnit.value,
            items: secondaryUnits,
            onChanged: (unit) {
              if (unit != null) viewModel.changeSecondaryUnit(unit);
            },
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => ValueInputField(
            value: viewModel.secondaryInputValue.value,
            onChanged: viewModel.onSecondaryInputChanged,
            onClear: () {
              viewModel.secondaryInputValue.value = '';
              viewModel.onSecondaryInputChanged('');
            },
            allowNegative: secondaryAllowNegative,
          ),
        ),
        
        if (category == WeatherUnitCategory.humidity) ...[
          const SizedBox(height: 24),
          const Text(
            'Atmospheric Pressure',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => ConverterDropdown(
              selectedUnit: viewModel.tertiaryUnit.value,
              items: WeatherUnitCategory.pressure.units,
              onChanged: (unit) {
                if (unit != null) viewModel.changeTertiaryUnit(unit);
              },
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => ValueInputField(
              value: viewModel.tertiaryInputValue.value,
              onChanged: viewModel.onTertiaryInputChanged,
              onClear: () {
                viewModel.tertiaryInputValue.value = '';
                viewModel.onTertiaryInputChanged('');
              },
              allowNegative: false,
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildFormulaInfo() {
    switch (category) {
      case WeatherUnitCategory.dewPoint:
        return const FormulaInfoCard(
          title: 'How is Dew Point calculated?',
          explanation: 'Dew point is calculated using the Magnus-Tetens approximation, which provides highly accurate results for typical meteorological conditions.',
          formula: 'Td = (237.7 × α) / (17.27 - α)\nα = [(17.27 × T) / (237.7 + T)] + ln(RH/100)',
          variables: [
            'Td: Dew Point Temperature (°C)',
            'T: Air Temperature (°C)',
            'RH: Relative Humidity (%)',
            'ln: Natural logarithm',
          ],
          note: 'The formula is highly accurate for temperatures between -40°C and +50°C.',
        );
      case WeatherUnitCategory.heatIndex:
        return const FormulaInfoCard(
          title: 'How is Heat Index calculated?',
          explanation: 'The Heat Index is calculated using the Steadman multiple regression equation adopted by the US National Weather Service (NOAA).',
          formula: 'HI = c₁ + c₂T + c₃R + c₄TR + c₅T² + c₆R² + c₇T²R + c₈TR² + c₉T²R²',
          variables: [
            'HI: Heat Index (°F)',
            'T: Air Temperature (°F)',
            'R: Relative Humidity (%)',
            'c₁ to c₉: Standard NWS regression constants',
          ],
          note: 'Heat Index is only scientifically valid for temperatures of 80°F (27°C) or higher, and relative humidity of 40% or more.',
        );
      case WeatherUnitCategory.windChill:
        return const FormulaInfoCard(
          title: 'How is Wind Chill calculated?',
          explanation: 'Wind chill is calculated using the Joint Action Group for Temperature Indices (JAG/TI) formula, standard across North America since 2001.',
          formula: 'WC = 35.74 + 0.6215T - 35.75(V^0.16) + 0.4275T(V^0.16)',
          variables: [
            'WC: Wind Chill Index (°F)',
            'T: Air Temperature (°F)',
            'V: Wind Speed (mph at 10 meters height)',
          ],
          note: 'Wind Chill is only defined for temperatures at or below 50°F (10°C) and wind speeds above 3 mph (4.8 km/h).',
        );
      case WeatherUnitCategory.wetBulb:
        return const FormulaInfoCard(
          title: 'How is Wet Bulb calculated?',
          explanation: 'Wet bulb temperature is approximated using Stull\'s empirical formula, which avoids complex iterative psychrometric charts.',
          formula: 'Tw = T × atan[0.151977 × √(RH% + 8.313659)] + atan(T + RH%) - atan(RH% - 1.676331) + 0.00391838 × (RH%^1.5) × atan(0.023101 × RH%) - 4.686035',
          variables: [
            'Tw: Wet Bulb Temperature (°C)',
            'T: Air Temperature (°C)',
            'RH%: Relative Humidity (in percent)',
            'atan: Arctangent trigonometric function',
          ],
          note: 'Stull\'s formula is an approximation accurate within 0.3°C for temperatures between -20°C and 50°C and RH between 5% and 99%.',
        );
      case WeatherUnitCategory.humidity:
        return const FormulaInfoCard(
          title: 'How are Humidity units converted?',
          explanation: 'Conversions between relative, absolute, specific humidity, and mixing ratio rely on calculating the actual vapor pressure (e) and saturation vapor pressure (es) using the Tetens equation.',
          formula: 'es = 6.112 × exp[(17.67 × T) / (T + 243.5)]\ne = es × (RH / 100)',
          variables: [
            'es: Saturation Vapor Pressure (hPa)',
            'e: Actual Vapor Pressure (hPa)',
            'T: Air Temperature (°C)',
            'RH: Relative Humidity (%)',
            'Pressure is required for Specific Humidity and Mixing Ratio',
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
