import 'package:flutter/material.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/utils/app_colors.dart';

class ConverterCard extends StatelessWidget {
  final String title;
  final String description; // Kept but hidden to match other screens, or we can just ignore it in build
  final IconData icon;
  final VoidCallback onTap;

  const ConverterCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, color: AppColors.primaryBlue),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConverterDropdown extends StatelessWidget {
  final WeatherUnit selectedUnit;
  final List<WeatherUnit> items;
  final ValueChanged<WeatherUnit?> onChanged;

  const ConverterDropdown({
    super.key,
    required this.selectedUnit,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCards,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<WeatherUnit>(
          value: selectedUnit,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.secondaryText),
          dropdownColor: AppColors.elevatedCards,
          items: items.map((unit) {
            return DropdownMenuItem<WeatherUnit>(
              value: unit,
              child: Text(
                '${unit.name} (${unit.symbol})',
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class ValueInputField extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool allowNegative;

  const ValueInputField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onClear,
    this.allowNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController.fromValue(
      TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      ),
    );

    return TextField(
      controller: controller,
      cursorColor: AppColors.primaryAccent,
      keyboardType:  TextInputType.numberWithOptions(
        decimal: true,
        signed: allowNegative,
      ),
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryText,
      ),
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: const TextStyle(color: AppColors.hintText),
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
        filled: true,
        fillColor: AppColors.surfaceCards,
        suffixIcon: value.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: AppColors.secondaryText),
                onPressed: onClear,
              )
            : null,
      ),
      onChanged: onChanged,
    );
  }
}

class ResultCard extends StatelessWidget {
  final String value;
  final String symbol;

  const ResultCard({
    super.key,
    required this.value,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Result',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                symbol,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SwapButton extends StatelessWidget {
  final VoidCallback onSwap;

  const SwapButton({
    super.key,
    required this.onSwap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        icon: const Icon(Icons.swap_vert),
        iconSize: 32,
        color: AppColors.primaryBlue,
        onPressed: onSwap,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.containerBackground,
          padding: const EdgeInsets.all(12),
        ),
      ),
    );
  }
}
