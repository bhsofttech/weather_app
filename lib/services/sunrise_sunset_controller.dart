import 'package:dart_suncalc/suncalc.dart';
import 'package:get/get.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';

class SunriseSunsetController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var searchedCity = 'New York'.obs;
  
  var sunrise = ''.obs;
  var sunset = ''.obs;
  var dawn = ''.obs;
  var dusk = ''.obs;
  var solarNoon = ''.obs;
  var goldenHour = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSunTimes('New York');
  }

  Future<void> fetchSunTimes(String city) async {
    try {
      isLoading(true);
      errorMessage('');
      searchedCity(city);
      
      List<Location> locations = await locationFromAddress(city);
      if (locations.isNotEmpty) {
        Location loc = locations.first;
        final times = SunCalc.getTimes(DateTime.now(), lat: loc.latitude, lng: loc.longitude);
        
        final DateFormat timeFormat = DateFormat.jm();
        
        sunrise.value = times.sunrise != null ? timeFormat.format(times.sunrise!.toLocal()) : '--';
        sunset.value = times.sunset != null ? timeFormat.format(times.sunset!.toLocal()) : '--';
        dawn.value = times.dawn != null ? timeFormat.format(times.dawn!.toLocal()) : '--';
        dusk.value = times.dusk != null ? timeFormat.format(times.dusk!.toLocal()) : '--';
        solarNoon.value = times.solarNoon != null ? timeFormat.format(times.solarNoon!.toLocal()) : '--';
        goldenHour.value = times.goldenHour != null ? timeFormat.format(times.goldenHour!.toLocal()) : '--';
      } else {
        errorMessage.value = 'Location not found';
      }
    } catch (e) {
      errorMessage.value = 'Failed to find location. Please check the city name.';
    } finally {
      isLoading(false);
    }
  }
}
