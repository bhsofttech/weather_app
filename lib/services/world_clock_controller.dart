import 'dart:async';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:weather/services/world_cities.dart';
import 'storage_service.dart';

class WorldClockController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  final RxList<String> allLocations = <String>[].obs;
  final RxList<String> filteredLocations = <String>[].obs;
  final RxList<String> favoriteCities = <String>[].obs;
  
  final RxString searchQuery = "".obs;
  final Rx<DateTime> currentTime = DateTime.now().obs;
  
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
    _loadTimezones();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      currentTime.value = DateTime.now();
    });
    
    debounce(searchQuery, (_) => _filterLocations(), time: const Duration(milliseconds: 300));
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _loadFavorites() {
    final storedFavs = _storageService.prefs.getStringList('world_clock_favorites');
    if (storedFavs != null) {
      // Ensure the saved favorites actually exist in our current map
      final validFavs = storedFavs.where((city) => worldCities.containsKey(city)).toList();
      favoriteCities.assignAll(validFavs);
    }
  }

  void _saveFavorites() {
    _storageService.prefs.setStringList('world_clock_favorites', favoriteCities.toList());
  }

  void toggleFavorite(String cityName) {
    if (favoriteCities.contains(cityName)) {
      favoriteCities.remove(cityName);
    } else {
      favoriteCities.add(cityName);
    }
    _saveFavorites();
    _filterLocations(); // Re-sort and re-filter
  }

  void _loadTimezones() {
    // Get all custom city names that actually exist in the timezone database
    final locations = worldCities.keys.where((cityName) {
      final tzId = worldCities[cityName];
      return tzId != null && tz.timeZoneDatabase.locations.containsKey(tzId);
    }).toList();
    
    allLocations.assignAll(locations);
    _filterLocations(); // Sorts and applies initial empty query
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _filterLocations();
  }

  void _filterLocations() {
    final query = searchQuery.value.toLowerCase().trim();
    List<String> baseList = allLocations.toList();
    
    if (query.isNotEmpty) {
      baseList = baseList.where((cityName) {
        return cityName.toLowerCase().contains(query);
      }).toList();
    }
    
    // Sort logic: Favorites always at the top, then alphabetically
    baseList.sort((a, b) {
      final aFav = favoriteCities.contains(a);
      final bFav = favoriteCities.contains(b);
      
      if (aFav && !bFav) return -1;
      if (!aFav && bFav) return 1;
      
      return a.compareTo(b);
    });

    filteredLocations.assignAll(baseList);
  }

  // Helper method to get the local time for a specific city
  DateTime getLocalTime(String cityName) {
    final timeZoneId = worldCities[cityName];
    if (timeZoneId == null) return currentTime.value; // Fallback
    
    try {
      final location = tz.getLocation(timeZoneId);
      return tz.TZDateTime.from(currentTime.value, location);
    } catch (e) {
      // Fallback for any unexpected timezone resolution errors
      return currentTime.value;
    }
  }
}
