import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/viewmodels/weather_converter_viewmodel.dart';
import 'package:weather/widgets/weather_converter_widgets.dart';
import 'package:weather/widgets/formula_info_card.dart';

class CommonConverterView extends StatelessWidget {
  final WeatherUnitCategory category;
  final IconData icon;

  const CommonConverterView({
    super.key,
    required this.category,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<WeatherConverterViewModel>();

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
              const SizedBox(height: 40),

              // Middle Section: FROM
              const Text(
                'From',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => ConverterDropdown(
                  selectedUnit: viewModel.fromUnit.value,
                  items: category.units,
                  onChanged: (unit) {
                    if (unit != null) viewModel.changeFromUnit(unit);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => ValueInputField(
                  value: viewModel.inputValue.value,
                  onChanged: viewModel.onInputChanged,
                  onClear: viewModel.clearInput,
                  allowNegative: category == WeatherUnitCategory.temperature || category == WeatherUnitCategory.waterTemperature,
                ),
              ),

              const SizedBox(height: 24),
              SwapButton(onSwap: viewModel.swapUnits),
              const SizedBox(height: 24),

              // Bottom Section: TO
              const Text(
                'To',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => ConverterDropdown(
                  selectedUnit: viewModel.toUnit.value,
                  items: category.units,
                  onChanged: (unit) {
                    if (unit != null) viewModel.changeToUnit(unit);
                  },
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => ResultCard(
                  value: viewModel.convertedValue.value,
                  symbol: viewModel.toUnit.value.symbol,
                ),
              ),
              const SizedBox(height: 24),
              
              // Copy Button
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final text = '${viewModel.convertedValue.value} ${viewModel.toUnit.value.symbol}';
                    Clipboard.setData(ClipboardData(text: text));
                    Get.snackbar(
                      'Copied',
                      'Result copied to clipboard',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.surfaceCards,
                      colorText: AppColors.textPrimary,
                      margin: const EdgeInsets.all(16),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy Result'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),

              Obx(() {
                if (viewModel.infoTitle.value.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 32.0),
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
                          Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  viewModel.infoTitle.value,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            viewModel.infoExplanation.value,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          if (viewModel.infoNote.value != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                viewModel.infoNote.value!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
              
              const SizedBox(height: 32),
              
              // Formula Information
              _buildFormulaInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormulaInfo() {
    switch (category) {
      case WeatherUnitCategory.airQuality:
        return const FormulaInfoCard(
          title: 'How is AQI calculated?',
          explanation: 'The Air Quality Index (AQI) is calculated using piecewise linear functions based on breakpoints defined by the US Environmental Protection Agency (EPA).',
          formula: 'Ip = [(Ihi - Ilo) / (BPhi - BPlo)] × (Cp - BPlo) + Ilo',
          variables: [
            'Ip: The index for pollutant p',
            'Cp: The truncated concentration of pollutant p',
            'BPhi: The concentration breakpoint that is ≥ Cp',
            'BPlo: The concentration breakpoint that is ≤ Cp',
            'Ihi: The AQI value corresponding to BPhi',
            'Ilo: The AQI value corresponding to BPlo',
          ],
          note: 'AQI values range from 0 to 500. PM2.5 and PM10 use different breakpoint tables due to their varying health impacts.',
        );
      case WeatherUnitCategory.vaporPressure:
        return const FormulaInfoCard(
          title: 'How is Vapor Pressure converted?',
          explanation: 'Vapor pressure is fundamentally a pressure measurement, so standard atmospheric pressure conversion factors apply.',
          formula: 'Standard conversions apply (e.g., 1 atm = 101325 Pa)',
          variables: [
            'Pa: Pascal (SI base unit)',
            'mbar / hPa: Common meteorological units',
          ],
          note: 'Saturation vapor pressure (which depends on temperature) dictates how much water vapor the air can hold before condensation occurs.',
        );
      case WeatherUnitCategory.airDensity:
        return const FormulaInfoCard(
          title: 'How is Air Density converted?',
          explanation: 'Air density is mass per unit volume. Standard mass and volume conversion factors are used.',
          formula: 'ρ = Mass / Volume',
          variables: [
            'ρ (rho): Air Density (e.g., kg/m³)',
            '1 kg/m³ = 0.001 g/cm³ = 1 g/L',
          ],
          note: 'Standard sea-level air density is approximately 1.225 kg/m³ at 15°C (59°F).',
        );
      case WeatherUnitCategory.waterVapor:
        return const FormulaInfoCard(
          title: 'How is Water Vapor Content converted?',
          explanation: 'Water vapor can be expressed as a mass per volume (Absolute Humidity) or mass per mass of dry air (Mixing Ratio).',
          formula: 'q = m_v / m_d\nAbsolute Humidity = m_v / V',
          variables: [
            'q: Specific humidity / mixing ratio',
            'm_v: Mass of water vapor',
            'm_d: Mass of dry air',
            'V: Volume of air',
          ],
          note: 'Converting between mass/volume (g/m³) and mass/mass (g/kg) requires knowing the air density. Standard sea-level density (1.225 kg/m³) is assumed if not provided.',
        );
      case WeatherUnitCategory.geopotentialHeight:
        return const FormulaInfoCard(
          title: 'How is Geopotential Height converted?',
          explanation: 'Geopotential height is a gravity-adjusted height. For most practical meteorological purposes near the surface, 1 geopotential meter (gpm) is nearly identical to 1 geometric meter.',
          formula: 'Z_g = (1 / g₀) ∫ g(z) dz',
          variables: [
            'Z_g: Geopotential height',
            'g₀: Standard gravity (9.80665 m/s²)',
            'g(z): Gravity at height z',
          ],
          note: 'In this offline converter, 1 gpm is treated as 1 standard meter.',
        );
      case WeatherUnitCategory.lapseRate:
        return const FormulaInfoCard(
          title: 'How is Lapse Rate converted?',
          explanation: 'Lapse rate is the rate of temperature decrease with altitude. Conversions combine temperature differences and length scales.',
          formula: 'Γ = - ΔT / Δz',
          variables: [
            'Γ (Gamma): Lapse rate',
            'ΔT: Change in temperature',
            'Δz: Change in altitude',
          ],
          note: '1 °C/km is equivalent to exactly 1 K/km. To convert to °F/1000 ft, multiply by ~0.5486.',
        );
      case WeatherUnitCategory.verticalVelocity:
        return const FormulaInfoCard(
          title: 'How is Vertical Velocity converted?',
          explanation: 'Vertical velocity is a measure of speed (distance over time), so standard speed conversions apply.',
          formula: 'w = Δz / Δt',
          variables: [
            'w: Vertical velocity',
            'Δz: Change in altitude',
            'Δt: Time interval',
          ],
          note: 'Positive values denote upward motion (updrafts), while negative values denote downward motion (downdrafts/subsidence).',
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
