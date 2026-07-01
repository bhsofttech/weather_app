import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/services/storage_service.dart';
import 'package:weather/utils/weather_conversion_utils.dart';

class AdvancedCalculatorViewModel extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  var currentCategory = WeatherUnitCategory.dewPoint.obs;

  // Primary Input
  var primaryInputValue = ''.obs;
  var primaryUnit = WeatherUnit.celsius.obs;

  // Secondary Input
  var secondaryInputValue = ''.obs;
  var secondaryUnit = WeatherUnit.relativeHumidity.obs;

  // Tertiary Input (Humidity only)
  var tertiaryInputValue = ''.obs;
  var tertiaryUnit = WeatherUnit.hectopascal.obs;

  // Result
  var resultValue = '0.00'.obs;
  var resultUnit = WeatherUnit.celsius.obs;

  var additionalInfo1 = ''.obs;
  var additionalInfo2 = ''.obs;

  var isFavorite = false.obs;
  var favoriteCategories = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLists();
  }

  void _loadLists() {
    favoriteCategories.value = _storageService.getFavoriteConverters();
    isFavorite.value = favoriteCategories.contains(currentCategory.value.title);
  }

  void setCategory(WeatherUnitCategory category) {
    currentCategory.value = category;
    _storageService.addRecentConverter(category.title);
    _loadLists();
    _initDefaultsForCategory(category);
    _calculateResult();
  }

  void _initDefaultsForCategory(WeatherUnitCategory category) {
    primaryInputValue.value = '';
    secondaryInputValue.value = '';
    tertiaryInputValue.value = '';
    
    switch (category) {
      case WeatherUnitCategory.dewPoint:
      case WeatherUnitCategory.heatIndex:
      case WeatherUnitCategory.wetBulb:
        primaryUnit.value = WeatherUnit.celsius;
        secondaryUnit.value = WeatherUnit.relativeHumidity;
        resultUnit.value = WeatherUnit.celsius;
        break;
      case WeatherUnitCategory.windChill:
        primaryUnit.value = WeatherUnit.celsius;
        secondaryUnit.value = WeatherUnit.kilometerPerHour;
        resultUnit.value = WeatherUnit.celsius;
        break;
      case WeatherUnitCategory.humidity:
        primaryUnit.value = WeatherUnit.relativeHumidity;
        secondaryUnit.value = WeatherUnit.celsius; // Temp
        tertiaryUnit.value = WeatherUnit.hectopascal; // Pressure
        resultUnit.value = WeatherUnit.absoluteHumidity;
        tertiaryInputValue.value = '1013.25'; // Default sea level pressure
        break;
      default:
        break;
    }
  }

  void onPrimaryInputChanged(String val) {
    primaryInputValue.value = val;
    _calculateResult();
  }

  void onSecondaryInputChanged(String val) {
    secondaryInputValue.value = val;
    _calculateResult();
  }

  void onTertiaryInputChanged(String val) {
    tertiaryInputValue.value = val;
    _calculateResult();
  }

  void changePrimaryUnit(WeatherUnit unit) {
    primaryUnit.value = unit;
    _calculateResult();
  }

  void changeSecondaryUnit(WeatherUnit unit) {
    secondaryUnit.value = unit;
    _calculateResult();
  }
  
  void changeTertiaryUnit(WeatherUnit unit) {
    tertiaryUnit.value = unit;
    _calculateResult();
  }

  void changeResultUnit(WeatherUnit unit) {
    resultUnit.value = unit;
    _calculateResult();
  }

  void clearInputs() {
    primaryInputValue.value = '';
    secondaryInputValue.value = '';
    if (currentCategory.value == WeatherUnitCategory.humidity) {
      tertiaryInputValue.value = '1013.25';
    } else {
      tertiaryInputValue.value = '';
    }
    _calculateResult();
  }

  void toggleFavorite() async {
    await _storageService.toggleFavoriteConverter(currentCategory.value.title);
    isFavorite.value = !isFavorite.value;
    _loadLists();
  }

  void _calculateResult() {
    double? pVal = double.tryParse(primaryInputValue.value);
    double? sVal = double.tryParse(secondaryInputValue.value);
    double? tVal = double.tryParse(tertiaryInputValue.value);

    additionalInfo1.value = '';
    additionalInfo2.value = '';

    if (pVal == null) {
      resultValue.value = '0.00';
      return;
    }

    double res = 0.0;

    switch (currentCategory.value) {
      case WeatherUnitCategory.dewPoint:
        if (sVal == null) return;
        res = WeatherConversionUtils.calculateDewPoint(pVal, primaryUnit.value, sVal);
        res = WeatherConversionUtils.convert(res, WeatherUnit.celsius, resultUnit.value, WeatherUnitCategory.temperature);
        
        // Calculate comfort level based on Dew Point in Celsius
        double dpC = WeatherConversionUtils.calculateDewPoint(pVal, primaryUnit.value, sVal);
        if (dpC < 13) {
          additionalInfo1.value = 'Comfort: Dry / Pleasant';
        } else if (dpC < 16) {
          additionalInfo1.value = 'Comfort: Comfortable';
        } else if (dpC < 18) {
          additionalInfo1.value = 'Comfort: Somewhat Uncomfortable';
        } else if (dpC < 21) {
          additionalInfo1.value = 'Comfort: Very Uncomfortable (Humid)';
        } else {
          additionalInfo1.value = 'Comfort: Extremely Uncomfortable (Oppressive)';
        }
        break;

      case WeatherUnitCategory.heatIndex:
        if (sVal == null) return;
        res = WeatherConversionUtils.calculateHeatIndex(pVal, primaryUnit.value, sVal);
        res = WeatherConversionUtils.convert(res, primaryUnit.value, resultUnit.value, WeatherUnitCategory.temperature);
        
        // Risk Category based on Heat Index in Fahrenheit
        double hiF = WeatherConversionUtils.calculateHeatIndex(pVal, primaryUnit.value, sVal);
        if (primaryUnit.value == WeatherUnit.celsius) {
           hiF = WeatherConversionUtils.convert(hiF, WeatherUnit.celsius, WeatherUnit.fahrenheit, WeatherUnitCategory.temperature);
        }

        additionalInfo1.value = 'Feels Like: ${res.toStringAsFixed(1)} ${resultUnit.value.symbol}';
        if (hiF < 80) {
          additionalInfo2.value = 'Risk: Safe';
        } else if (hiF < 90) {
          additionalInfo2.value = 'Risk: Caution (Fatigue possible)';
        } else if (hiF < 103) {
          additionalInfo2.value = 'Risk: Extreme Caution (Cramps likely)';
        } else if (hiF < 125) {
          additionalInfo2.value = 'Risk: Danger (Heat exhaustion likely)';
        } else {
          additionalInfo2.value = 'Risk: Extreme Danger (Heat stroke highly likely)';
        }
        break;

      case WeatherUnitCategory.windChill:
        if (sVal == null) return;
        res = WeatherConversionUtils.calculateWindChill(pVal, primaryUnit.value, sVal, secondaryUnit.value);
        res = WeatherConversionUtils.convert(res, primaryUnit.value, resultUnit.value, WeatherUnitCategory.temperature);
        
        additionalInfo1.value = 'Feels Like: ${res.toStringAsFixed(1)} ${resultUnit.value.symbol}';
        
        // Check if conditions met
        double tF = WeatherConversionUtils.convert(pVal, primaryUnit.value, WeatherUnit.fahrenheit, WeatherUnitCategory.temperature);
        double vMph = WeatherConversionUtils.convert(sVal, secondaryUnit.value, WeatherUnit.milePerHour, WeatherUnitCategory.windSpeed);
        if (tF > 50 || vMph <= 3) {
          additionalInfo2.value = 'Wind Chill is undefined for these conditions (T > 50°F or Wind <= 3mph)';
        }
        break;

      case WeatherUnitCategory.wetBulb:
        if (sVal == null) return;
        res = WeatherConversionUtils.calculateWetBulb(pVal, primaryUnit.value, sVal);
        res = WeatherConversionUtils.convert(res, primaryUnit.value, resultUnit.value, WeatherUnitCategory.temperature);
        
        double originalInTarget = WeatherConversionUtils.convert(pVal, primaryUnit.value, resultUnit.value, WeatherUnitCategory.temperature);
        double diff = originalInTarget - res;
        additionalInfo1.value = 'Depression (Difference): ${diff.toStringAsFixed(1)} ${resultUnit.value.symbol}';
        break;

      case WeatherUnitCategory.humidity:
        if (sVal == null || tVal == null) return;
        double tC = WeatherConversionUtils.convert(sVal, secondaryUnit.value, WeatherUnit.celsius, WeatherUnitCategory.temperature);
        double pPa = WeatherConversionUtils.convert(tVal, tertiaryUnit.value, WeatherUnit.hectopascal, WeatherUnitCategory.pressure);
        
        res = WeatherConversionUtils.calculateAdvancedHumidity(
          pVal, primaryUnit.value, resultUnit.value, tC, pPa
        );
        break;
      default:
        break;
    }

    resultValue.value = res.toStringAsFixed(4).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
    if (resultValue.value.endsWith('.')) {
      resultValue.value = resultValue.value.substring(0, resultValue.value.length - 1);
    }
    if (resultValue.value.isEmpty) {
       resultValue.value = '0';
    }
  }

  bool isInputValid(String input, {bool allowNegative = true}) {
    if (input.isEmpty) return true;
    if (input == '-' && allowNegative) return true;
    
    final parsed = double.tryParse(input);
    if (parsed == null) return false;

    if (parsed < 0 && !allowNegative) {
      return false;
    }

    return true;
  }
}
