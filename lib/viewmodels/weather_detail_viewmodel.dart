import 'package:get/get.dart';
import '../models/weather_detail_model.dart';
import '../services/weather_service.dart';

class WeatherDetailViewModel extends GetxController {
  final String cityUrl;
  
  WeatherDetailViewModel({required this.cityUrl});

  var weatherDetail = Rx<WeatherDetailModel?>(null);
  var isLoading = true.obs;
  var errorMessage = ''.obs;

  final WeatherService _weatherService = WeatherService();

  @override
  void onInit() {
    fetchWeatherDetail();
    super.onInit();
  }

  void fetchWeatherDetail() async {
    try {
      isLoading(true);
      errorMessage('');
      var detail = await _weatherService.fetchWeatherDetail(cityUrl);
      weatherDetail.value = detail;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading(false);
    }
  }
}
