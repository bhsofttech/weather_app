enum WeatherUnitCategory {
  temperature,
  windSpeed,
  pressure,
  rainfall,
  snowDepth,
  visibility,
  humidity,
  dewPoint,
  heatIndex,
  windChill,
  wetBulb,
  uvIndex,
  solarRadiation,
  // Phase 3
  waveHeight,
  wavePeriod,
  waterTemperature,
  waterDepth,
  aviationAltitude,
  windDirection,
  // Phase 4
  airQuality,
  concentration,
  vaporPressure,
  airDensity,
  waterVapor,
  geopotentialHeight,
  lapseRate,
  verticalVelocity,
}

enum WeatherUnit {
  // Temperature
  celsius,
  fahrenheit,
  kelvin,
  rankine,
  reaumur,

  // Wind Speed & Vertical Velocity
  meterPerSecond,
  kilometerPerHour,
  milePerHour,
  knot,
  footPerSecond,
  beaufort,
  centimeterPerSecond,
  footPerMinute,

  // Pressure & Vapor Pressure
  pascal,
  kilopascal,
  hectopascal,
  millibar,
  bar,
  atm,
  psi,
  mmHg,
  inHg,

  // Length/Depth/Altitude
  millimeter,
  centimeter,
  meter,
  kilometer,
  inch,
  foot,
  yard,
  mile,
  nauticalMile,
  fathom,
  flightLevel,
  geopotentialMeter,

  // Humidity & Water Vapor
  relativeHumidity,
  absoluteHumidity, // g/m³
  specificHumidity, // g/kg
  mixingRatio, // g/kg
  kilogramPerCubicMeter,
  milligramPerLiter,

  // Solar Radiation
  wattPerSquareMeter,
  kilowattPerSquareMeter,
  milliwattPerSquareCentimeter,
  btuPerHourSquareFoot,
  caloriePerSquareCentimeterMinute,

  // Time
  millisecond,
  second,
  minute,

  // Wind Direction
  degree,
  compass8Point,
  compass16Point,
  compass32Point,

  // Air Quality
  aqi,
  pm25,
  pm10,

  // Concentration
  ppm,
  ppb,
  ppt,
  milligramPerCubicMeter,
  microgramPerCubicMeter,
  nanogramPerCubicMeter,

  // Air Density
  gramPerCubicCentimeter,
  gramPerLiter,
  poundPerCubicFoot,

  // Lapse Rate
  celsiusPerKm,
  fahrenheitPer1000ft,
  kelvinPerKm,
}

extension WeatherUnitCategoryExtension on WeatherUnitCategory {
  String get title {
    switch (this) {
      case WeatherUnitCategory.temperature: return 'Temperature';
      case WeatherUnitCategory.windSpeed: return 'Wind Speed';
      case WeatherUnitCategory.pressure: return 'Atmospheric Pressure';
      case WeatherUnitCategory.rainfall: return 'Rainfall';
      case WeatherUnitCategory.snowDepth: return 'Snow Depth';
      case WeatherUnitCategory.visibility: return 'Visibility';
      case WeatherUnitCategory.humidity: return 'Humidity';
      case WeatherUnitCategory.dewPoint: return 'Dew Point';
      case WeatherUnitCategory.heatIndex: return 'Heat Index';
      case WeatherUnitCategory.windChill: return 'Wind Chill';
      case WeatherUnitCategory.wetBulb: return 'Wet Bulb';
      case WeatherUnitCategory.uvIndex: return 'UV Index';
      case WeatherUnitCategory.solarRadiation: return 'Solar Radiation';
      case WeatherUnitCategory.waveHeight: return 'Wave Height';
      case WeatherUnitCategory.wavePeriod: return 'Wave Period';
      case WeatherUnitCategory.waterTemperature: return 'Water Temperature';
      case WeatherUnitCategory.waterDepth: return 'Water Depth';
      case WeatherUnitCategory.aviationAltitude: return 'Aviation Altitude';
      case WeatherUnitCategory.windDirection: return 'Wind Direction';
      case WeatherUnitCategory.airQuality: return 'Air Quality';
      case WeatherUnitCategory.concentration: return 'Concentration';
      case WeatherUnitCategory.vaporPressure: return 'Vapor Pressure';
      case WeatherUnitCategory.airDensity: return 'Air Density';
      case WeatherUnitCategory.waterVapor: return 'Water Vapor Content';
      case WeatherUnitCategory.geopotentialHeight: return 'Geopotential Height';
      case WeatherUnitCategory.lapseRate: return 'Atmospheric Lapse Rate';
      case WeatherUnitCategory.verticalVelocity: return 'Vertical Air Velocity';
    }
  }

  String get description {
    switch (this) {
      case WeatherUnitCategory.temperature: return 'Convert temperature units';
      case WeatherUnitCategory.windSpeed: return 'Convert wind speed units';
      case WeatherUnitCategory.pressure: return 'Convert pressure units';
      case WeatherUnitCategory.rainfall: return 'Convert rainfall amounts';
      case WeatherUnitCategory.snowDepth: return 'Convert snow depth amounts';
      case WeatherUnitCategory.visibility: return 'Convert visibility distance';
      case WeatherUnitCategory.humidity: return 'Convert humidity measures';
      case WeatherUnitCategory.dewPoint: return 'Calculate dew point from temp and humidity';
      case WeatherUnitCategory.heatIndex: return 'Calculate heat index from temp and humidity';
      case WeatherUnitCategory.windChill: return 'Calculate wind chill from temp and wind speed';
      case WeatherUnitCategory.wetBulb: return 'Calculate wet bulb from temp and humidity';
      case WeatherUnitCategory.uvIndex: return 'UV Index Reference Guide';
      case WeatherUnitCategory.solarRadiation: return 'Convert solar radiation units';
      case WeatherUnitCategory.waveHeight: return 'Convert wave height and check sea states';
      case WeatherUnitCategory.wavePeriod: return 'Convert wave period durations';
      case WeatherUnitCategory.waterTemperature: return 'Convert ocean and pool temperatures';
      case WeatherUnitCategory.waterDepth: return 'Convert depth for lakes and oceans';
      case WeatherUnitCategory.aviationAltitude: return 'Convert flight levels and altitudes';
      case WeatherUnitCategory.windDirection: return 'Convert between degrees and compass points';
      case WeatherUnitCategory.airQuality: return 'Convert AQI and Particulate Matter';
      case WeatherUnitCategory.concentration: return 'Convert atmospheric concentrations';
      case WeatherUnitCategory.vaporPressure: return 'Convert vapor pressure units';
      case WeatherUnitCategory.airDensity: return 'Convert air density units';
      case WeatherUnitCategory.waterVapor: return 'Convert water vapor content';
      case WeatherUnitCategory.geopotentialHeight: return 'Convert geopotential heights';
      case WeatherUnitCategory.lapseRate: return 'Convert atmospheric lapse rates';
      case WeatherUnitCategory.verticalVelocity: return 'Convert vertical velocities';
    }
  }

  List<WeatherUnit> get units {
    switch (this) {
      case WeatherUnitCategory.temperature:
        return [WeatherUnit.celsius, WeatherUnit.fahrenheit, WeatherUnit.kelvin, WeatherUnit.rankine, WeatherUnit.reaumur];
      case WeatherUnitCategory.waterTemperature:
        return [WeatherUnit.celsius, WeatherUnit.fahrenheit, WeatherUnit.kelvin, WeatherUnit.rankine];
      case WeatherUnitCategory.windSpeed:
        return [WeatherUnit.meterPerSecond, WeatherUnit.kilometerPerHour, WeatherUnit.milePerHour, WeatherUnit.knot, WeatherUnit.footPerSecond, WeatherUnit.beaufort];
      case WeatherUnitCategory.pressure:
      case WeatherUnitCategory.vaporPressure:
        return [WeatherUnit.pascal, WeatherUnit.kilopascal, WeatherUnit.hectopascal, WeatherUnit.millibar, WeatherUnit.bar, WeatherUnit.atm, WeatherUnit.psi, WeatherUnit.mmHg, WeatherUnit.inHg];
      case WeatherUnitCategory.rainfall:
      case WeatherUnitCategory.snowDepth:
        return [WeatherUnit.millimeter, WeatherUnit.centimeter, WeatherUnit.meter, WeatherUnit.inch, WeatherUnit.foot];
      case WeatherUnitCategory.waveHeight:
        return [WeatherUnit.millimeter, WeatherUnit.centimeter, WeatherUnit.meter, WeatherUnit.kilometer, WeatherUnit.inch, WeatherUnit.foot, WeatherUnit.yard];
      case WeatherUnitCategory.waterDepth:
        return [WeatherUnit.millimeter, WeatherUnit.centimeter, WeatherUnit.meter, WeatherUnit.kilometer, WeatherUnit.inch, WeatherUnit.foot, WeatherUnit.yard, WeatherUnit.fathom, WeatherUnit.nauticalMile];
      case WeatherUnitCategory.visibility:
        return [WeatherUnit.meter, WeatherUnit.kilometer, WeatherUnit.foot, WeatherUnit.mile, WeatherUnit.nauticalMile];
      case WeatherUnitCategory.aviationAltitude:
        return [WeatherUnit.meter, WeatherUnit.kilometer, WeatherUnit.foot, WeatherUnit.mile, WeatherUnit.nauticalMile, WeatherUnit.flightLevel];
      case WeatherUnitCategory.geopotentialHeight:
        return [WeatherUnit.meter, WeatherUnit.kilometer, WeatherUnit.foot, WeatherUnit.geopotentialMeter];
      case WeatherUnitCategory.humidity:
        return [WeatherUnit.relativeHumidity, WeatherUnit.absoluteHumidity, WeatherUnit.specificHumidity, WeatherUnit.mixingRatio];
      case WeatherUnitCategory.dewPoint:
      case WeatherUnitCategory.wetBulb:
        return [WeatherUnit.celsius, WeatherUnit.fahrenheit, WeatherUnit.kelvin];
      case WeatherUnitCategory.heatIndex:
      case WeatherUnitCategory.windChill:
        return [WeatherUnit.celsius, WeatherUnit.fahrenheit];
      case WeatherUnitCategory.uvIndex:
        return [];
      case WeatherUnitCategory.solarRadiation:
        return [WeatherUnit.wattPerSquareMeter, WeatherUnit.kilowattPerSquareMeter, WeatherUnit.milliwattPerSquareCentimeter, WeatherUnit.btuPerHourSquareFoot, WeatherUnit.caloriePerSquareCentimeterMinute];
      case WeatherUnitCategory.wavePeriod:
        return [WeatherUnit.millisecond, WeatherUnit.second, WeatherUnit.minute];
      case WeatherUnitCategory.windDirection:
        return [WeatherUnit.degree, WeatherUnit.compass8Point, WeatherUnit.compass16Point, WeatherUnit.compass32Point];
      case WeatherUnitCategory.airQuality:
        return [WeatherUnit.aqi, WeatherUnit.pm25, WeatherUnit.pm10];
      case WeatherUnitCategory.concentration:
        return [WeatherUnit.ppm, WeatherUnit.ppb, WeatherUnit.ppt, WeatherUnit.milligramPerCubicMeter, WeatherUnit.microgramPerCubicMeter, WeatherUnit.nanogramPerCubicMeter];
      case WeatherUnitCategory.airDensity:
        return [WeatherUnit.kilogramPerCubicMeter, WeatherUnit.gramPerCubicCentimeter, WeatherUnit.gramPerLiter, WeatherUnit.poundPerCubicFoot];
      case WeatherUnitCategory.waterVapor:
        return [WeatherUnit.absoluteHumidity, WeatherUnit.specificHumidity, WeatherUnit.kilogramPerCubicMeter, WeatherUnit.milligramPerLiter];
      case WeatherUnitCategory.lapseRate:
        return [WeatherUnit.celsiusPerKm, WeatherUnit.fahrenheitPer1000ft, WeatherUnit.kelvinPerKm];
      case WeatherUnitCategory.verticalVelocity:
        return [WeatherUnit.meterPerSecond, WeatherUnit.centimeterPerSecond, WeatherUnit.footPerSecond, WeatherUnit.footPerMinute, WeatherUnit.kilometerPerHour];
    }
  }
}

extension WeatherUnitExtension on WeatherUnit {
  String get symbol {
    switch (this) {
      case WeatherUnit.celsius: return '°C';
      case WeatherUnit.fahrenheit: return '°F';
      case WeatherUnit.kelvin: return 'K';
      case WeatherUnit.rankine: return '°R';
      case WeatherUnit.reaumur: return '°Ré';
      case WeatherUnit.meterPerSecond: return 'm/s';
      case WeatherUnit.kilometerPerHour: return 'km/h';
      case WeatherUnit.milePerHour: return 'mph';
      case WeatherUnit.knot: return 'kn';
      case WeatherUnit.footPerSecond: return 'ft/s';
      case WeatherUnit.beaufort: return 'Bft';
      case WeatherUnit.centimeterPerSecond: return 'cm/s';
      case WeatherUnit.footPerMinute: return 'ft/min';
      case WeatherUnit.pascal: return 'Pa';
      case WeatherUnit.kilopascal: return 'kPa';
      case WeatherUnit.hectopascal: return 'hPa';
      case WeatherUnit.millibar: return 'mbar';
      case WeatherUnit.bar: return 'bar';
      case WeatherUnit.atm: return 'atm';
      case WeatherUnit.psi: return 'psi';
      case WeatherUnit.mmHg: return 'mmHg';
      case WeatherUnit.inHg: return 'inHg';
      case WeatherUnit.millimeter: return 'mm';
      case WeatherUnit.centimeter: return 'cm';
      case WeatherUnit.meter: return 'm';
      case WeatherUnit.kilometer: return 'km';
      case WeatherUnit.inch: return 'in';
      case WeatherUnit.foot: return 'ft';
      case WeatherUnit.yard: return 'yd';
      case WeatherUnit.mile: return 'mi';
      case WeatherUnit.nauticalMile: return 'nmi';
      case WeatherUnit.fathom: return 'ftm';
      case WeatherUnit.flightLevel: return 'FL';
      case WeatherUnit.geopotentialMeter: return 'gpm';
      case WeatherUnit.relativeHumidity: return '%';
      case WeatherUnit.absoluteHumidity: return 'g/m³';
      case WeatherUnit.specificHumidity: return 'g/kg';
      case WeatherUnit.mixingRatio: return 'g/kg';
      case WeatherUnit.kilogramPerCubicMeter: return 'kg/m³';
      case WeatherUnit.milligramPerLiter: return 'mg/L';
      case WeatherUnit.wattPerSquareMeter: return 'W/m²';
      case WeatherUnit.kilowattPerSquareMeter: return 'kW/m²';
      case WeatherUnit.milliwattPerSquareCentimeter: return 'mW/cm²';
      case WeatherUnit.btuPerHourSquareFoot: return 'BTU/hr·ft²';
      case WeatherUnit.caloriePerSquareCentimeterMinute: return 'cal/cm²/min';
      case WeatherUnit.millisecond: return 'ms';
      case WeatherUnit.second: return 's';
      case WeatherUnit.minute: return 'min';
      case WeatherUnit.degree: return '°';
      case WeatherUnit.compass8Point:
      case WeatherUnit.compass16Point:
      case WeatherUnit.compass32Point: return '';
      case WeatherUnit.aqi: return 'AQI';
      case WeatherUnit.pm25: return 'µg/m³';
      case WeatherUnit.pm10: return 'µg/m³';
      case WeatherUnit.ppm: return 'ppm';
      case WeatherUnit.ppb: return 'ppb';
      case WeatherUnit.ppt: return 'ppt';
      case WeatherUnit.milligramPerCubicMeter: return 'mg/m³';
      case WeatherUnit.microgramPerCubicMeter: return 'µg/m³';
      case WeatherUnit.nanogramPerCubicMeter: return 'ng/m³';
      case WeatherUnit.gramPerCubicCentimeter: return 'g/cm³';
      case WeatherUnit.gramPerLiter: return 'g/L';
      case WeatherUnit.poundPerCubicFoot: return 'lb/ft³';
      case WeatherUnit.celsiusPerKm: return '°C/km';
      case WeatherUnit.fahrenheitPer1000ft: return '°F/1000ft';
      case WeatherUnit.kelvinPerKm: return 'K/km';
    }
  }

  String get name {
    switch (this) {
      case WeatherUnit.celsius: return 'Celsius';
      case WeatherUnit.fahrenheit: return 'Fahrenheit';
      case WeatherUnit.kelvin: return 'Kelvin';
      case WeatherUnit.rankine: return 'Rankine';
      case WeatherUnit.reaumur: return 'Réaumur';
      case WeatherUnit.meterPerSecond: return 'Meter/Second';
      case WeatherUnit.kilometerPerHour: return 'Kilometer/Hour';
      case WeatherUnit.milePerHour: return 'Mile/Hour';
      case WeatherUnit.knot: return 'Knot';
      case WeatherUnit.footPerSecond: return 'Foot/Second';
      case WeatherUnit.beaufort: return 'Beaufort Scale';
      case WeatherUnit.centimeterPerSecond: return 'Centimeter/Second';
      case WeatherUnit.footPerMinute: return 'Foot/Minute';
      case WeatherUnit.pascal: return 'Pascal';
      case WeatherUnit.kilopascal: return 'Kilopascal';
      case WeatherUnit.hectopascal: return 'Hectopascal';
      case WeatherUnit.millibar: return 'Millibar';
      case WeatherUnit.bar: return 'Bar';
      case WeatherUnit.atm: return 'Atmosphere';
      case WeatherUnit.psi: return 'PSI';
      case WeatherUnit.mmHg: return 'mmHg';
      case WeatherUnit.inHg: return 'inHg';
      case WeatherUnit.millimeter: return 'Millimeter';
      case WeatherUnit.centimeter: return 'Centimeter';
      case WeatherUnit.meter: return 'Meter';
      case WeatherUnit.kilometer: return 'Kilometer';
      case WeatherUnit.inch: return 'Inch';
      case WeatherUnit.foot: return 'Foot';
      case WeatherUnit.yard: return 'Yard';
      case WeatherUnit.mile: return 'Mile';
      case WeatherUnit.nauticalMile: return 'Nautical Mile';
      case WeatherUnit.fathom: return 'Fathom';
      case WeatherUnit.flightLevel: return 'Flight Level';
      case WeatherUnit.geopotentialMeter: return 'Geopotential Meter';
      case WeatherUnit.relativeHumidity: return 'Relative Humidity';
      case WeatherUnit.absoluteHumidity: return 'Absolute Humidity (g/m³)';
      case WeatherUnit.specificHumidity: return 'Specific Humidity (g/kg)';
      case WeatherUnit.mixingRatio: return 'Mixing Ratio (g/kg)';
      case WeatherUnit.kilogramPerCubicMeter: return 'Kilogram/Cubic Meter';
      case WeatherUnit.milligramPerLiter: return 'Milligram/Liter';
      case WeatherUnit.wattPerSquareMeter: return 'Watt/Square Meter';
      case WeatherUnit.kilowattPerSquareMeter: return 'Kilowatt/Square Meter';
      case WeatherUnit.milliwattPerSquareCentimeter: return 'Milliwatt/Sq Centimeter';
      case WeatherUnit.btuPerHourSquareFoot: return 'BTU/Hour·Sq Foot';
      case WeatherUnit.caloriePerSquareCentimeterMinute: return 'Calorie/Sq cm/Min';
      case WeatherUnit.millisecond: return 'Millisecond';
      case WeatherUnit.second: return 'Second';
      case WeatherUnit.minute: return 'Minute';
      case WeatherUnit.degree: return 'Degree';
      case WeatherUnit.compass8Point: return '8-Point Compass';
      case WeatherUnit.compass16Point: return '16-Point Compass';
      case WeatherUnit.compass32Point: return '32-Point Compass';
      case WeatherUnit.aqi: return 'AQI';
      case WeatherUnit.pm25: return 'PM2.5';
      case WeatherUnit.pm10: return 'PM10';
      case WeatherUnit.ppm: return 'Parts Per Million (ppm)';
      case WeatherUnit.ppb: return 'Parts Per Billion (ppb)';
      case WeatherUnit.ppt: return 'Parts Per Trillion (ppt)';
      case WeatherUnit.milligramPerCubicMeter: return 'Milligram/Cubic Meter';
      case WeatherUnit.microgramPerCubicMeter: return 'Microgram/Cubic Meter';
      case WeatherUnit.nanogramPerCubicMeter: return 'Nanogram/Cubic Meter';
      case WeatherUnit.gramPerCubicCentimeter: return 'Gram/Cubic Centimeter';
      case WeatherUnit.gramPerLiter: return 'Gram/Liter';
      case WeatherUnit.poundPerCubicFoot: return 'Pound/Cubic Foot';
      case WeatherUnit.celsiusPerKm: return 'Celsius/Kilometer';
      case WeatherUnit.fahrenheitPer1000ft: return 'Fahrenheit/1000 ft';
      case WeatherUnit.kelvinPerKm: return 'Kelvin/Kilometer';
    }
  }
}
