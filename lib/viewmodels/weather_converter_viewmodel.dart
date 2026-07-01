import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/services/storage_service.dart';
import 'package:weather/utils/weather_conversion_utils.dart';

class WeatherConverterViewModel extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  // Observables
  var currentCategory = WeatherUnitCategory.temperature.obs;
  
  var fromUnit = WeatherUnit.celsius.obs;
  var toUnit = WeatherUnit.fahrenheit.obs;
  
  var inputValue = ''.obs;
  var convertedValue = '0.00'.obs;

  var infoTitle = ''.obs;
  var infoExplanation = ''.obs;
  var infoNote = RxnString();

  var isFavorite = false.obs;

  var favoriteCategories = <String>[].obs;
  var recentCategories = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLists();
    _loadStateForCategory(currentCategory.value);
  }

  void _loadLists() {
    favoriteCategories.value = _storageService.getFavoriteConverters();
    recentCategories.value = _storageService.getRecentConverters();
  }

  void setCategory(WeatherUnitCategory category) {
    currentCategory.value = category;
    _storageService.addRecentConverter(category.title);
    _loadLists(); // Refresh recent list
    _loadStateForCategory(category);
  }

  void _loadStateForCategory(WeatherUnitCategory category) {
    // Check favorites
    isFavorite.value = favoriteCategories.contains(category.title);

    // Load Last From Unit
    final lastFromStr = _storageService.getLastUnit(category.title, 'from');
    if (lastFromStr != null) {
      final unit = _parseUnit(lastFromStr);
      if (unit != null) fromUnit.value = unit;
    } else {
      fromUnit.value = category.units.first;
    }

    // Load Last To Unit
    final lastToStr = _storageService.getLastUnit(category.title, 'to');
    if (lastToStr != null) {
      final unit = _parseUnit(lastToStr);
      if (unit != null) toUnit.value = unit;
    } else {
      toUnit.value = category.units.length > 1 ? category.units[1] : category.units.first;
    }

    // Clear input value when entering the screen
    inputValue.value = '';

    _calculateConversion();
  }

  WeatherUnit? _parseUnit(String name) {
    for (var u in WeatherUnit.values) {
      if (u.name == name) return u;
    }
    return null;
  }

  void changeFromUnit(WeatherUnit unit) {
    fromUnit.value = unit;
    _storageService.saveLastUnit(currentCategory.value.title, 'from', unit.name);
    _calculateConversion();
  }

  void changeToUnit(WeatherUnit unit) {
    toUnit.value = unit;
    _storageService.saveLastUnit(currentCategory.value.title, 'to', unit.name);
    _calculateConversion();
  }

  void onInputChanged(String value) {
    inputValue.value = value;
    final parsed = double.tryParse(value) ?? 0.0;
    _storageService.saveLastValue(currentCategory.value.title, parsed);
    _calculateConversion();
  }

  void clearInput() {
    inputValue.value = '';
    _storageService.saveLastValue(currentCategory.value.title, 0.0);
    _calculateConversion();
  }

  void swapUnits() {
    final temp = fromUnit.value;
    fromUnit.value = toUnit.value;
    toUnit.value = temp;

    _storageService.saveLastUnit(currentCategory.value.title, 'from', fromUnit.value.name);
    _storageService.saveLastUnit(currentCategory.value.title, 'to', toUnit.value.name);

    _calculateConversion();
  }

  void toggleFavorite() async {
    await _storageService.toggleFavoriteConverter(currentCategory.value.title);
    isFavorite.value = !isFavorite.value;
    _loadLists();
  }

  void _calculateConversion() {
    if (inputValue.value.isEmpty) {
      convertedValue.value = '0.00';
      _updateInfo(0.0);
      return;
    }

    double? val = double.tryParse(inputValue.value);
    if (val == null) {
      convertedValue.value = 'Invalid';
      _updateInfo(0.0);
      return;
    }

    final result = WeatherConversionUtils.convert(
      val,
      fromUnit.value,
      toUnit.value,
      currentCategory.value,
    );

    if (result.isNaN) {
      convertedValue.value = 'N/A';
    } else {
      convertedValue.value = result.toStringAsFixed(4).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      if (convertedValue.value.endsWith('.')) {
        convertedValue.value = convertedValue.value.substring(0, convertedValue.value.length - 1);
      }
      if (convertedValue.value.isEmpty) {
         convertedValue.value = '0';
      }
    }
    
    _updateInfo(val);
  }

  bool isInputValid(String input) {
    if (input.isEmpty) return true;
    
    bool canBeNegative = currentCategory.value == WeatherUnitCategory.temperature ||
                         currentCategory.value == WeatherUnitCategory.waterTemperature ||
                         currentCategory.value == WeatherUnitCategory.lapseRate ||
                         currentCategory.value == WeatherUnitCategory.verticalVelocity ||
                         currentCategory.value == WeatherUnitCategory.geopotentialHeight;

    if (input == '-' && canBeNegative) return true;
    
    final parsed = double.tryParse(input);
    if (parsed == null) return false;

    if (parsed < 0 && !canBeNegative) {
      return false;
    }

    return true;
  }

  void _updateInfo(double val) {
    infoTitle.value = '';
    infoExplanation.value = '';
    infoNote.value = null;

    if (val == 0.0 && inputValue.value.isEmpty) return;

    switch (currentCategory.value) {
      case WeatherUnitCategory.waveHeight:
        infoTitle.value = 'Sea State (Douglas Sea Scale)';
        double m = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.meter, currentCategory.value);
        if (m < 0.1) infoExplanation.value = 'Calm (glassy to rippled)';
        else if (m < 0.5) infoExplanation.value = 'Smooth (wavelets)';
        else if (m < 1.25) infoExplanation.value = 'Slight';
        else if (m < 2.5) infoExplanation.value = 'Moderate';
        else if (m < 4.0) infoExplanation.value = 'Rough';
        else if (m < 6.0) infoExplanation.value = 'Very Rough';
        else if (m < 9.0) infoExplanation.value = 'High';
        else if (m < 14.0) infoExplanation.value = 'Very High';
        else infoExplanation.value = 'Phenomenal';
        infoNote.value = 'The Douglas Sea Scale measures the height of waves and ocean swell.';
        break;
      
      case WeatherUnitCategory.wavePeriod:
        infoTitle.value = 'Wave Period Categories';
        double s = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.second, currentCategory.value);
        if (s < 5) infoExplanation.value = 'Short Period (Chop, localized wind waves)';
        else if (s < 9) infoExplanation.value = 'Medium Period (Average wind swell)';
        else if (s < 14) infoExplanation.value = 'Long Period (Ground swell, carries more energy)';
        else infoExplanation.value = 'Very Long Period (Powerful ground swell, often from distant storms)';
        infoNote.value = 'Wave period is the time it takes for two successive wave crests to pass a fixed point.';
        break;

      case WeatherUnitCategory.waterTemperature:
        infoTitle.value = 'Water Comfort Level';
        double c = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.celsius, currentCategory.value);
        if (c < 10) infoExplanation.value = 'Freezing (Dangerous without proper gear)';
        else if (c < 16) infoExplanation.value = 'Cold (Wetsuit recommended for swimming)';
        else if (c < 21) infoExplanation.value = 'Cool (Refreshing, comfortable for active swimming)';
        else if (c < 26) infoExplanation.value = 'Comfortable (Ideal pool/ocean temperature)';
        else if (c < 29) infoExplanation.value = 'Warm (Very comfortable)';
        else infoExplanation.value = 'Hot (Like bath water)';
        break;

      case WeatherUnitCategory.waterDepth:
        infoTitle.value = 'Depth Reference';
        double m2 = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.meter, currentCategory.value);
        if (m2 < 3) infoExplanation.value = 'Shallow (Typical swimming pool depth)';
        else if (m2 < 10) infoExplanation.value = 'Recreational diving limit for beginners';
        else if (m2 < 40) infoExplanation.value = 'Maximum limit for recreational scuba diving';
        else if (m2 < 200) infoExplanation.value = 'Sunlight zone (Epipelagic)';
        else if (m2 < 1000) infoExplanation.value = 'Twilight zone (Mesopelagic)';
        else if (m2 < 4000) infoExplanation.value = 'Midnight zone (Bathypelagic)';
        else infoExplanation.value = 'Abyssal zone (Deep ocean)';
        break;

      case WeatherUnitCategory.aviationAltitude:
        infoTitle.value = 'Aviation Altitude Reference';
        double ft = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.foot, currentCategory.value);
        if (ft < 1000) infoExplanation.value = 'Pattern altitude (General Aviation)';
        else if (ft < 10000) infoExplanation.value = 'Low Altitude (Oxygen usually not required)';
        else if (ft < 18000) infoExplanation.value = 'Medium Altitude (Oxygen required for extended time)';
        else if (ft < 45000) infoExplanation.value = 'High Altitude (Class A airspace, Commercial cruising)';
        else infoExplanation.value = 'Extreme Altitude (Military, specialized aircraft)';
        break;
        
      case WeatherUnitCategory.airQuality:
        infoTitle.value = 'Air Quality Index (AQI)';
        double aqi = WeatherConversionUtils.convertAqi(val, fromUnit.value, WeatherUnit.aqi);
        if (aqi.isNaN) aqi = val; // If input is already AQI
        if (aqi <= 50) infoExplanation.value = 'Good: Air quality is considered satisfactory, and air pollution poses little or no risk.';
        else if (aqi <= 100) infoExplanation.value = 'Moderate: Air quality is acceptable; however, there may be a risk for some people, particularly those who are unusually sensitive to air pollution.';
        else if (aqi <= 150) infoExplanation.value = 'Unhealthy for Sensitive Groups: Members of sensitive groups may experience health effects. The general public is less likely to be affected.';
        else if (aqi <= 200) infoExplanation.value = 'Unhealthy: Some members of the general public may experience health effects; members of sensitive groups may experience more serious health effects.';
        else if (aqi <= 300) infoExplanation.value = 'Very Unhealthy: Health alert: The risk of health effects is increased for everyone.';
        else infoExplanation.value = 'Hazardous: Health warning of emergency conditions: everyone is more likely to be affected.';
        break;

      case WeatherUnitCategory.vaporPressure:
        infoTitle.value = 'Vapor Pressure';
        infoExplanation.value = 'Vapor pressure is the pressure exerted by a vapor in thermodynamic equilibrium with its condensed phases at a given temperature in a closed system.';
        infoNote.value = 'In meteorology, it helps determine the amount of moisture in the air and is crucial for predicting condensation and cloud formation.';
        break;

      case WeatherUnitCategory.airDensity:
        infoTitle.value = 'Air Density Impact';
        double kgm3 = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.kilogramPerCubicMeter, currentCategory.value);
        if (kgm3 < 0.5) infoExplanation.value = 'Very Low Density (High Altitude/Stratosphere)';
        else if (kgm3 < 1.0) infoExplanation.value = 'Low Density (Typical above 2000m / 6500ft)';
        else if (kgm3 < 1.2) infoExplanation.value = 'Moderate Density (Warm or elevated air)';
        else if (kgm3 < 1.3) infoExplanation.value = 'Standard Density (Sea level, ~15°C)';
        else infoExplanation.value = 'High Density (Cold, dense arctic air)';
        infoNote.value = 'Air density critically affects aircraft lift, engine performance, and projectile ballistics.';
        break;

      case WeatherUnitCategory.waterVapor:
        infoTitle.value = 'Water Vapor Content';
        infoExplanation.value = 'Measures the actual mass of water vapor present in a given volume or mass of air.';
        infoNote.value = 'This is directly linked to absolute humidity and mixing ratios, forming the basis for precipitation forecasting.';
        break;

      case WeatherUnitCategory.geopotentialHeight:
        infoTitle.value = 'Geopotential Height Reference';
        infoExplanation.value = 'Geopotential height approximates actual height above sea level but adjusts for the variation of gravity with latitude and elevation.';
        infoNote.value = 'Meteorologists use it heavily on weather maps (e.g., 500 hPa chart) to find troughs and ridges.';
        break;
        
      case WeatherUnitCategory.lapseRate:
        infoTitle.value = 'Atmospheric Stability';
        double ckm = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.celsiusPerKm, currentCategory.value);
        if (ckm < 0) infoExplanation.value = 'Temperature Inversion (Highly Stable)';
        else if (ckm < 5.0) infoExplanation.value = 'Stable Atmosphere (Resists vertical motion)';
        else if (ckm < 9.8) infoExplanation.value = 'Conditionally Unstable (Common in troposphere)';
        else infoExplanation.value = 'Absolutely Unstable (Strong convective potential)';
        infoNote.value = 'The Dry Adiabatic Lapse Rate is ~9.8 °C/km. The Moist Adiabatic Lapse Rate averages ~5-6 °C/km.';
        break;

      case WeatherUnitCategory.verticalVelocity:
        infoTitle.value = 'Convective Updrafts/Downdrafts';
        double ms = WeatherConversionUtils.convert(val, fromUnit.value, WeatherUnit.meterPerSecond, currentCategory.value);
        if (ms < -10) infoExplanation.value = 'Severe Downdraft / Microburst';
        else if (ms < -2) infoExplanation.value = 'Moderate Downdraft (Sinking air)';
        else if (ms < 0) infoExplanation.value = 'Weak subsidence';
        else if (ms == 0) infoExplanation.value = 'Neutral (No vertical motion)';
        else if (ms < 2) infoExplanation.value = 'Weak Updraft (Fair weather cumulus)';
        else if (ms < 10) infoExplanation.value = 'Moderate Updraft (Building cumulonimbus)';
        else if (ms < 25) infoExplanation.value = 'Strong Updraft (Severe thunderstorm)';
        else infoExplanation.value = 'Extreme Updraft (Supercell / Tornadic storm)';
        break;
      
      default:
        break;
    }
  }
}
