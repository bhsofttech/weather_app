import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/weather_detail_model.dart';

class WeatherService {
  Future<List<CityModel>> fetchList(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final document = parser.parse(response.body);
        final elements = document.querySelectorAll('li > a');
        
        List<CityModel> items = [];
        for (var element in elements) {
          final spanElement = element.querySelector('.link-text');
          if (spanElement != null) {
            final name = spanElement.text.trim();
            final urlPath = element.attributes['href'] ?? '';
            items.add(CityModel(name: name, url: urlPath));
          }
        }
        return items;
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch list: $e');
    }
  }

  Future<List<CityModel>> fetchCities(String url) async {
    return fetchList(url);
  }

  Future<List<CountryModel>> fetchCountries() async {
    const String url = 'https://weather.metoffice.gov.uk/world/list';
    
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final document = parser.parse(response.body);
        final elements = document.querySelectorAll('li > a');
        
        List<CountryModel> items = [];
        for (var element in elements) {
          final spanElement = element.querySelector('.link-text');
          if (spanElement != null) {
            final name = spanElement.text.trim();
            final urlPath = element.attributes['href'] ?? '';
            items.add(CountryModel(name: name, url: urlPath));
          }
        }
        return items;
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch list: $e');
    }
  }

  Future<WeatherDetailModel> fetchWeatherDetail(String path) async {
    final String url = 'https://weather.metoffice.gov.uk$path';
    
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final document = parser.parse(response.body);
        
        // 1. Parse Next Hour
        NextHourWeather? nextHour;
        final nextHourDiv = document.querySelector('.snapshot.next-hour');
        if (nextHourDiv != null) {
          final tempSpan = nextHourDiv.querySelector('.snapshot-temperature span[aria-hidden="true"]');
          final conditionDiv = nextHourDiv.querySelector('.heading-l');
          final feelsLikeSpan = nextHourDiv.querySelector('.next-hour-feels-like-temperature');
          
          final ul = nextHourDiv.querySelector('.snapshot-list');
          String rainChance = '';
          String windInfo = '';
          if (ul != null) {
            final lis = ul.querySelectorAll('li');
            if (lis.length >= 2) {
               rainChance = lis[1].querySelectorAll('span').last.text.trim();
            }
            if (lis.length >= 3) {
               windInfo = lis[2].querySelector('.text-short')?.text.trim() ?? '';
            }
          }
          
          nextHour = NextHourWeather(
            temperature: tempSpan?.text.trim() ?? '',
            condition: conditionDiv?.text.trim() ?? '',
            feelsLike: feelsLikeSpan?.text.trim() ?? '',
            rainChance: rainChance,
            windInfo: windInfo,
          );
        }

        // 2. Parse Daily Forecast
        List<DayForecast> dailyForecasts = [];
        final dayTabs = document.querySelectorAll('#dayTabs .day-tab');
        for (var tab in dayTabs) {
          final dateShort = tab.querySelector('.date-short')?.text.trim() ?? '';
          final dateLong = tab.querySelector('.date-long')?.text.trim() ?? '';
          
          final maxTempSpan = tab.querySelector('.tab-temp-high span[aria-hidden="true"]');
          final minTempSpan = tab.querySelector('.tab-temp-low span[aria-hidden="true"]');
          
          dailyForecasts.add(DayForecast(
            dateStr: dateShort,
            dateLong: dateLong,
            maxTemp: maxTempSpan?.text.trim() ?? '',
            minTemp: minTempSpan?.text.trim() ?? '',
          ));
        }

        // 3. Parse Hourly Forecast
        Map<String, List<HourlyForecast>> hourlyForecasts = {};
        final tables = document.querySelectorAll('.forecast-table.hourly-table');
        for (var table in tables) {
          final dateStr = table.attributes['data-date'] ?? 'Unknown Date';
          List<HourlyForecast> dayHourly = [];
          
          // Times
          final timeThs = table.querySelectorAll('thead tr td');
          final times = timeThs.map((e) => e.text.trim()).toList();
          
          // Temperature
          final tempRow = table.querySelector('.weather-temperature-row');
          final tempTds = tempRow?.querySelectorAll('td') ?? [];
          
          // Precipitation
          final precipRow = table.querySelector('.precipitation-chance-row');
          final precipTds = precipRow?.querySelectorAll('td') ?? [];
          
          // Wind
          final windRow = table.querySelector('.wind-row');
          final windTds = windRow?.querySelectorAll('td') ?? [];
          
          for (int i = 0; i < times.length; i++) {
            String tempText = '';
            if (i < tempTds.length) {
                tempText = tempTds[i].text.trim();
            }
            String precipText = '';
            if (i < precipTds.length) {
                precipText = precipTds[i].text.trim();
            }
            String windText = '';
            if (i < windTds.length) {
                windText = windTds[i].text.trim();
            }
            
            dayHourly.add(HourlyForecast(
              time: times[i],
              temperature: tempText,
              rainChance: precipText,
              windSpeed: windText,
            ));
          }
          hourlyForecasts[dateStr] = dayHourly;
        }

        // 4. Parse Daily Overview
        DailyOverview? dailyOverview;
        final overviewCards = document.querySelectorAll('.daily-overview-cards .card');
        if (overviewCards.isNotEmpty) {
          String windGust = '';
          String feelsLikeHigh = '';
          String feelsLikeLow = '';
          String nextRain = '';
          String humHigh = '';
          String humLow = '';
          String uvLevel = '';
          String uvMsg = '';
          String visHighKm = '';
          String visHighDesc = '';
          String visLowKm = '';
          String visLowDesc = '';

          for (var card in overviewCards) {
            if (card.classes.contains('wind-card')) {
              windGust = card.querySelector('.card-data')?.text.trim() ?? '';
            } else if (card.classes.contains('temperature-card')) {
              final spans = card.querySelectorAll('.card-data');
              if (spans.length >= 2) {
                feelsLikeHigh = spans[0].text.trim();
                feelsLikeLow = spans[1].text.trim();
              }
            } else if (card.classes.contains('precipitation-card')) {
              nextRain = card.querySelector('.card-message')?.text.trim() ?? '';
            } else if (card.classes.contains('humidity-card')) {
              final spans = card.querySelectorAll('.card-data');
              if (spans.length >= 2) {
                humHigh = spans[0].text.trim();
                humLow = spans[1].text.trim();
              }
            } else if (card.classes.contains('uv-card')) {
              uvLevel = card.querySelector('.card-data')?.text.trim() ?? '';
              uvMsg = card.querySelector('.card-message')?.text.trim() ?? '';
            } else if (card.classes.contains('visibility-card')) {
              final spans = card.querySelectorAll('.card-data');
              if (spans.length >= 4) {
                visHighKm = spans[0].text.trim();
                visHighDesc = spans[1].text.trim();
                visLowKm = spans[2].text.trim();
                visLowDesc = spans[3].text.trim();
              }
            }
          }
          dailyOverview = DailyOverview(
            windGust: windGust,
            feelsLikeHigh: feelsLikeHigh,
            feelsLikeLow: feelsLikeLow,
            nextRainMessage: nextRain,
            humidityHigh: humHigh,
            humidityLow: humLow,
            uvLevel: uvLevel,
            uvMessage: uvMsg,
            visibilityHighKm: visHighKm,
            visibilityHighDesc: visHighDesc,
            visibilityLowKm: visLowKm,
            visibilityLowDesc: visLowDesc,
          );
        }

        return WeatherDetailModel(
          nextHour: nextHour,
          dailyForecasts: dailyForecasts,
          hourlyForecasts: hourlyForecasts,
          dailyOverview: dailyOverview,
        );
      } else {
        throw Exception('Failed to load detail data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch weather detail: $e');
    }
  }
}
