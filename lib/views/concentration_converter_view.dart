import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/viewmodels/concentration_viewmodel.dart';
import 'package:weather/widgets/formula_info_card.dart';
import 'package:weather/widgets/weather_converter_widgets.dart';

class ConcentrationConverterView extends StatelessWidget {
  final WeatherUnitCategory category = WeatherUnitCategory.concentration;
  final IconData icon = Icons.bubble_chart;

  const ConcentrationConverterView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.put(ConcentrationViewModel());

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
                ),
              ),

              const SizedBox(height: 24),
              
              // Conditional MW Input
              Obx(() {
                if (viewModel.showMwInput.value) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24.0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.containerBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.withOpacity(0.5), width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.science, color: Colors.amber, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Molecular Weight (g/mol)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ValueInputField(
                          value: viewModel.mwValue.value,
                          onChanged: viewModel.onMwChanged,
                          onClear: viewModel.clearMw,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Required for converting between volume (ppm/ppb/ppt) and mass (mg/m³ / µg/m³).',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),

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

              const SizedBox(height: 32),
              
              // Formula Information
              const FormulaInfoCard(
                title: 'How is Concentration calculated?',
                explanation: 'Concentrations can be expressed as mass per volume (e.g., mg/m³) or volume per volume (e.g., ppm, ppb).',
                formula: 'mg/m³ = (ppm × MW) / 24.45\nppm = (mg/m³ × 24.45) / MW',
                variables: [
                  'MW: Molecular weight of the substance (g/mol)',
                  '24.45: Volume (liters) of a mole (g) of a gas at 25 °C and 1 atm',
                ],
                note: 'Conversions between volume-based units (e.g., ppm to ppb) do not require molecular weight. Conversions crossing between volume and mass require the specific molecular weight of the gas.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
