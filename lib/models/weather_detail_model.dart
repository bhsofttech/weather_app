class WeatherDetailModel {
  final NextHourWeather? nextHour;
  final List<DayForecast> dailyForecasts;
  final Map<String, List<HourlyForecast>> hourlyForecasts;
  final DailyOverview? dailyOverview;

  WeatherDetailModel({
    this.nextHour,
    required this.dailyForecasts,
    required this.hourlyForecasts,
    this.dailyOverview,
  });
}

class DailyOverview {
  final String windGust;
  final String feelsLikeHigh;
  final String feelsLikeLow;
  final String nextRainMessage;
  final String humidityHigh;
  final String humidityLow;
  final String uvLevel;
  final String uvMessage;
  final String visibilityHighKm;
  final String visibilityHighDesc;
  final String visibilityLowKm;
  final String visibilityLowDesc;

  DailyOverview({
    this.windGust = '',
    this.feelsLikeHigh = '',
    this.feelsLikeLow = '',
    this.nextRainMessage = '',
    this.humidityHigh = '',
    this.humidityLow = '',
    this.uvLevel = '',
    this.uvMessage = '',
    this.visibilityHighKm = '',
    this.visibilityHighDesc = '',
    this.visibilityLowKm = '',
    this.visibilityLowDesc = '',
  });
}

class NextHourWeather {
  final String temperature;
  final String condition;
  final String feelsLike;
  final String rainChance;
  final String windInfo;

  NextHourWeather({
    required this.temperature,
    required this.condition,
    required this.feelsLike,
    required this.rainChance,
    required this.windInfo,
  });
}

class DayForecast {
  final String dateStr;
  final String dateLong;
  final String maxTemp;
  final String minTemp;

  DayForecast({
    required this.dateStr,
    required this.dateLong,
    required this.maxTemp,
    required this.minTemp,
  });
}

class HourlyForecast {
  final String time;
  final String temperature;
  final String rainChance;
  final String windSpeed;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.rainChance,
    required this.windSpeed,
  });
}
