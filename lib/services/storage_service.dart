import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences prefs;

  Future<StorageService> init() async {
    prefs = await SharedPreferences.getInstance();
    return this;
  }

  // --- Weather Converter Storage Methods ---

  // Favorites
  List<String> getFavoriteConverters() {
    return prefs.getStringList('weather_converter_favorites') ?? [];
  }

  Future<void> toggleFavoriteConverter(String categoryTitle) async {
    final favorites = getFavoriteConverters();
    if (favorites.contains(categoryTitle)) {
      favorites.remove(categoryTitle);
    } else {
      favorites.add(categoryTitle);
    }
    await prefs.setStringList('weather_converter_favorites', favorites);
  }

  // Recently Used
  List<String> getRecentConverters() {
    return prefs.getStringList('weather_converter_recent') ?? [];
  }

  Future<void> addRecentConverter(String categoryTitle) async {
    final recents = getRecentConverters();
    recents.remove(categoryTitle); // Remove if exists to move to top
    recents.insert(0, categoryTitle);
    if (recents.length > 5) {
      recents.removeLast(); // Keep only last 5
    }
    await prefs.setStringList('weather_converter_recent', recents);
  }

  // Last State (From/To units and value)
  String? getLastUnit(String categoryTitle, String type) {
    return prefs.getString('weather_converter_${categoryTitle}_last_$type');
  }

  Future<void> saveLastUnit(String categoryTitle, String type, String unit) async {
    await prefs.setString('weather_converter_${categoryTitle}_last_$type', unit);
  }

  double? getLastValue(String categoryTitle) {
    return prefs.getDouble('weather_converter_${categoryTitle}_last_value');
  }

  Future<void> saveLastValue(String categoryTitle, double value) async {
    await prefs.setDouble('weather_converter_${categoryTitle}_last_value', value);
  }
}
