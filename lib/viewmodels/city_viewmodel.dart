import 'package:get/get.dart';
import '../models/city_model.dart';
import '../services/weather_service.dart';

class CityViewModel extends GetxController {
  final String listUrl;

  CityViewModel({this.listUrl = 'https://weather.metoffice.gov.uk/world/united_states_of_america/list'});

  var cities = <CityModel>[].obs;
  var allCities = <CityModel>[];
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  
  final WeatherService _weatherService = WeatherService();

  @override
  void onInit() {
    fetchCities();
    super.onInit();
  }

  void fetchCities() async {
    try {
      isLoading(true);
      errorMessage('');
      var fetchedCities = await _weatherService.fetchCities(listUrl);
      allCities = fetchedCities;
      cities.value = fetchedCities;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading(false);
    }
  }

  void searchCities(String query) {
    if (query.isEmpty) {
      cities.value = allCities;
    } else {
      cities.value = allCities
          .where((city) => city.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }
}
