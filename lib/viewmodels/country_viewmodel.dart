import 'package:get/get.dart';
import '../models/country_model.dart';
import '../services/weather_service.dart';

class CountryViewModel extends GetxController {
  final String listUrl;

  CountryViewModel({this.listUrl = 'https://weather.metoffice.gov.uk/world/list'});

  var countries = <CountryModel>[].obs;
  var allCountries = <CountryModel>[];
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  
  final WeatherService _weatherService = WeatherService();

  @override
  void onInit() {
    fetchCountries();
    super.onInit();
  }

  void fetchCountries() async {
    try {
      isLoading(true);
      errorMessage('');
      var fetchedCountries = await _weatherService.fetchCountries();
      allCountries = fetchedCountries;
      countries.value = fetchedCountries;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading(false);
    }
  }

  void searchCountries(String query) {
    if (query.isEmpty) {
      countries.value = allCountries;
    } else {
      countries.value = allCountries
          .where((country) => country.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }
}
