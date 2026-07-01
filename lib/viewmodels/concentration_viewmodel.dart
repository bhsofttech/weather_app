import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/services/storage_service.dart';
import 'package:weather/utils/weather_conversion_utils.dart';

class ConcentrationViewModel extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  final category = WeatherUnitCategory.concentration;

  var fromUnit = WeatherUnit.ppm.obs;
  var toUnit = WeatherUnit.milligramPerCubicMeter.obs;
  
  var inputValue = ''.obs;
  var mwValue = ''.obs; // Molecular weight
  var convertedValue = '0.00'.obs;
  
  var isFavorite = false.obs;
  var showMwInput = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadState();
  }

  void _loadState() {
    isFavorite.value = _storageService.getFavoriteConverters().contains(category.title);

    final lastFromStr = _storageService.getLastUnit(category.title, 'from');
    if (lastFromStr != null) {
      final unit = _parseUnit(lastFromStr);
      if (unit != null) fromUnit.value = unit;
    } else {
      fromUnit.value = WeatherUnit.ppm;
    }

    final lastToStr = _storageService.getLastUnit(category.title, 'to');
    if (lastToStr != null) {
      final unit = _parseUnit(lastToStr);
      if (unit != null) toUnit.value = unit;
    } else {
      toUnit.value = WeatherUnit.milligramPerCubicMeter;
    }

    _updateMwVisibility();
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
    _storageService.saveLastUnit(category.title, 'from', unit.name);
    _updateMwVisibility();
    _calculateConversion();
  }

  void changeToUnit(WeatherUnit unit) {
    toUnit.value = unit;
    _storageService.saveLastUnit(category.title, 'to', unit.name);
    _updateMwVisibility();
    _calculateConversion();
  }

  void onInputChanged(String value) {
    inputValue.value = value;
    final parsed = double.tryParse(value) ?? 0.0;
    _storageService.saveLastValue(category.title, parsed);
    _calculateConversion();
  }

  void clearInput() {
    inputValue.value = '';
    _storageService.saveLastValue(category.title, 0.0);
    _calculateConversion();
  }

  void onMwChanged(String value) {
    mwValue.value = value;
    _calculateConversion();
  }

  void clearMw() {
    mwValue.value = '';
    _calculateConversion();
  }

  void swapUnits() {
    final temp = fromUnit.value;
    fromUnit.value = toUnit.value;
    toUnit.value = temp;

    _storageService.saveLastUnit(category.title, 'from', fromUnit.value.name);
    _storageService.saveLastUnit(category.title, 'to', toUnit.value.name);

    _updateMwVisibility();
    _calculateConversion();
  }

  void toggleFavorite() async {
    await _storageService.toggleFavoriteConverter(category.title);
    isFavorite.value = !isFavorite.value;
    // We should refresh the list in dashboard if needed, but since it's global, we just update local state.
    // Dashboard typically refreshes on resume.
  }

  void _updateMwVisibility() {
    bool isFromVol = fromUnit.value == WeatherUnit.ppm || fromUnit.value == WeatherUnit.ppb || fromUnit.value == WeatherUnit.ppt;
    bool isToVol = toUnit.value == WeatherUnit.ppm || toUnit.value == WeatherUnit.ppb || toUnit.value == WeatherUnit.ppt;
    
    showMwInput.value = (isFromVol != isToVol);
  }

  void _calculateConversion() {
    if (inputValue.value.isEmpty) {
      convertedValue.value = '0.00';
      return;
    }

    double? val = double.tryParse(inputValue.value);
    if (val == null) {
      convertedValue.value = 'Invalid';
      return;
    }

    double mw = 0.0;
    if (showMwInput.value) {
      mw = double.tryParse(mwValue.value) ?? 0.0;
    }

    final result = WeatherConversionUtils.convertConcentration(
      val,
      fromUnit.value,
      toUnit.value,
      mw,
    );

    if (result.isNaN) {
      convertedValue.value = 'Requires MW';
    } else {
      convertedValue.value = result.toStringAsFixed(4).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      if (convertedValue.value.endsWith('.')) {
        convertedValue.value = convertedValue.value.substring(0, convertedValue.value.length - 1);
      }
      if (convertedValue.value.isEmpty) {
         convertedValue.value = '0';
      }
    }
  }

  bool isInputValid(String input) {
    if (input.isEmpty) return true;
    final parsed = double.tryParse(input);
    if (parsed == null || parsed < 0) return false;
    return true;
  }
}
