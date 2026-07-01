import 'package:get/get.dart';
import 'package:weather/models/weather_unit_models.dart';
import 'package:weather/services/storage_service.dart';

class WindDirectionViewModel extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  var currentCategory = WeatherUnitCategory.windDirection.obs;

  var degrees = 0.0.obs;

  var isFavorite = false.obs;
  var favoriteCategories = <String>[].obs;

  final List<String> compass16 = [
    "N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
    "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"
  ];

  final List<String> compass32 = [
    "N", "NbE", "NNE", "NEbN", "NE", "NEbE", "ENE", "EbN",
    "E", "EbS", "ESE", "SEbE", "SE", "SEbS", "SSE", "SbE",
    "S", "SbW", "SSW", "SWbS", "SW", "SWbW", "WSW", "WbS",
    "W", "WbN", "WNW", "NWbW", "NW", "NWbN", "NNW", "NbW"
  ];

  final Map<String, String> compassNames16 = {
    "N": "North", "NNE": "North-Northeast", "NE": "Northeast", "ENE": "East-Northeast",
    "E": "East", "ESE": "East-Southeast", "SE": "Southeast", "SSE": "South-Southeast",
    "S": "South", "SSW": "South-Southwest", "SW": "Southwest", "WSW": "West-Southwest",
    "W": "West", "WNW": "West-Northwest", "NW": "Northwest", "NNW": "North-Northwest"
  };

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
  }

  void toggleFavorite() async {
    await _storageService.toggleFavoriteConverter(currentCategory.value.title);
    isFavorite.value = !isFavorite.value;
    _loadLists();
  }

  void setDegrees(double deg) {
    double normalized = deg % 360;
    if (normalized < 0) normalized += 360;
    degrees.value = normalized;
  }

  void setFromCompass16(String point) {
    int index = compass16.indexOf(point);
    if (index != -1) {
      setDegrees(index * 22.5);
    }
  }

  String get compass8Point {
    int val = ((degrees.value / 45) + 0.5).floor();
    return compass16[(val % 8) * 2];
  }

  String get compass16Point {
    int val = ((degrees.value / 22.5) + 0.5).floor();
    return compass16[val % 16];
  }

  String get compass32Point {
    int val = ((degrees.value / 11.25) + 0.5).floor();
    return compass32[val % 32];
  }

  String get fullName => compassNames16[compass16Point] ?? '';
}
