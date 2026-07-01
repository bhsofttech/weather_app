import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/viewmodels/wind_direction_viewmodel.dart';
import 'package:weather/widgets/weather_converter_widgets.dart';

class WindDirectionView extends StatelessWidget {
  final WeatherUnitCategory category;
  final IconData icon;

  const WindDirectionView({
    super.key,
    required this.category,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.put(WindDirectionViewModel());
    viewModel.setCategory(category);
    
    // Controller for the text input
    final TextEditingController textController = TextEditingController(text: '0');
    
    // Sync text field when slider moves, but avoid loops
    ever(viewModel.degrees, (double deg) {
      String newText = deg.toStringAsFixed(1).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      if (newText.endsWith('.')) newText = newText.substring(0, newText.length - 1);
      if (newText.isEmpty) newText = '0';
      if (textController.text != newText) {
        textController.text = newText;
      }
    });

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

              // Input Section
              const Text(
                'Wind Direction (Degrees)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              
              TextField(
                controller: textController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                onChanged: (val) {
                  double? parsed = double.tryParse(val);
                  if (parsed != null) {
                    viewModel.setDegrees(parsed);
                  }
                },
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.primaryText),
                cursorColor: AppColors.primaryAccent,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceCards,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                  suffixText: '°',
                  suffixStyle: const TextStyle(fontSize: 18, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              
              Obx(
                () => Slider(
                  value: viewModel.degrees.value,
                  min: 0,
                  max: 360,
                  divisions: 360,
                  activeColor: AppColors.primaryBlue,
                  inactiveColor: AppColors.primaryBlue.withOpacity(0.2),
                  onChanged: (val) {
                    viewModel.setDegrees(val);
                  },
                ),
              ),

              const SizedBox(height: 40),

              // Result Section
              const Text(
                'Compass Conversions',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              Obx(
                () => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.containerBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        viewModel.fullName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildCompassResult('8-Point', viewModel.compass8Point),
                          _buildCompassResult('16-Point', viewModel.compass16Point),
                          _buildCompassResult('32-Point', viewModel.compass32Point),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
              
              // Info Panel
              Container(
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
                    const Row(
                      children: [
                        Icon(Icons.explore, color: AppColors.primaryBlue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Compass Points Explained',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Wind direction is reported by the direction from which it originates. For example, a northerly wind blows from the north to the south.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '0° or 360° is True North. 90° is East. 180° is South. 270° is West.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompassResult(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
