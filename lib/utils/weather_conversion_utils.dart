import 'dart:math';
import 'package:weather/models/weather_unit_models.dart';

class WeatherConversionUtils {
  static double convert(
      double value, WeatherUnit from, WeatherUnit to, WeatherUnitCategory category) {
    if (from == to) return value;

    switch (category) {
      case WeatherUnitCategory.temperature:
        return _convertTemperature(value, from, to);
      case WeatherUnitCategory.windSpeed:
        return _convertWindSpeed(value, from, to);
      case WeatherUnitCategory.pressure:
        return _convertPressure(value, from, to);
      case WeatherUnitCategory.rainfall:
      case WeatherUnitCategory.snowDepth:
      case WeatherUnitCategory.visibility:
      case WeatherUnitCategory.waveHeight:
      case WeatherUnitCategory.waterDepth:
        return _convertLength(value, from, to);
      case WeatherUnitCategory.solarRadiation:
        return _convertSolarRadiation(value, from, to);
      case WeatherUnitCategory.wavePeriod:
        return _convertTime(value, from, to);
      case WeatherUnitCategory.waterTemperature:
        return _convertTemperature(value, from, to);
      case WeatherUnitCategory.aviationAltitude:
        return _convertAltitude(value, from, to);
      case WeatherUnitCategory.vaporPressure:
        return _convertPressure(value, from, to);
      case WeatherUnitCategory.airDensity:
        return _convertDensity(value, from, to);
      case WeatherUnitCategory.waterVapor:
        return _convertWaterVapor(value, from, to);
      case WeatherUnitCategory.geopotentialHeight:
        return _convertLength(value, from, to);
      case WeatherUnitCategory.lapseRate:
        return _convertLapseRate(value, from, to);
      case WeatherUnitCategory.verticalVelocity:
        return _convertWindSpeed(value, from, to);
      case WeatherUnitCategory.airQuality:
        return convertAqi(value, from, to);
      case WeatherUnitCategory.concentration:
        // By default without MW, try volume-volume or mass-mass.
        return convertConcentration(value, from, to, 0.0);
      default:
        return value; // For categories like uvIndex or complex ones handled separately
    }
  }

  // Temperature conversions (Base: Celsius)
  static double _convertTemperature(double value, WeatherUnit from, WeatherUnit to) {
    // 1. Convert everything to Celsius first
    double inCelsius = value;
    switch (from) {
      case WeatherUnit.celsius:
        break;
      case WeatherUnit.fahrenheit:
        inCelsius = (value - 32) * 5 / 9;
        break;
      case WeatherUnit.kelvin:
        inCelsius = value - 273.15;
        break;
      case WeatherUnit.rankine:
        inCelsius = (value - 491.67) * 5 / 9;
        break;
      case WeatherUnit.reaumur:
        inCelsius = value * 1.25;
        break;
      default:
        break;
    }

    // 2. Convert from Celsius to Target
    switch (to) {
      case WeatherUnit.celsius:
        return inCelsius;
      case WeatherUnit.fahrenheit:
        return (inCelsius * 9 / 5) + 32;
      case WeatherUnit.kelvin:
        return inCelsius + 273.15;
      case WeatherUnit.rankine:
        return (inCelsius + 273.15) * 9 / 5;
      case WeatherUnit.reaumur:
        return inCelsius * 0.8;
      default:
        return inCelsius;
    }
  }

  // Wind Speed conversions (Base: m/s)
  static double _convertWindSpeed(double value, WeatherUnit from, WeatherUnit to) {
    // 1. Convert to m/s
    double inMs = value;
    switch (from) {
      case WeatherUnit.meterPerSecond:
        break;
      case WeatherUnit.kilometerPerHour:
        inMs = value / 3.6;
        break;
      case WeatherUnit.milePerHour:
        inMs = value * 0.44704;
        break;
      case WeatherUnit.knot:
        inMs = value * 0.514444;
        break;
      case WeatherUnit.footPerSecond:
        inMs = value * 0.3048;
        break;
      case WeatherUnit.beaufort:
        // Empirical formula: v = 0.836 * B^(3/2)
        inMs = 0.836 * pow(value.clamp(0, 12), 1.5);
        break;
      case WeatherUnit.centimeterPerSecond:
        inMs = value / 100.0;
        break;
      case WeatherUnit.footPerMinute:
        inMs = value * 0.00508;
        break;
      default:
        break;
    }

    // 2. Convert from m/s to target
    switch (to) {
      case WeatherUnit.meterPerSecond:
        return inMs;
      case WeatherUnit.kilometerPerHour:
        return inMs * 3.6;
      case WeatherUnit.milePerHour:
        return inMs / 0.44704;
      case WeatherUnit.knot:
        return inMs / 0.514444;
      case WeatherUnit.footPerSecond:
        return inMs / 0.3048;
      case WeatherUnit.beaufort:
        // B = (v / 0.836)^(2/3)
        if (inMs <= 0) return 0;
        return pow((inMs / 0.836), (2 / 3)).toDouble();
      case WeatherUnit.centimeterPerSecond:
        return inMs * 100.0;
      case WeatherUnit.footPerMinute:
        return inMs / 0.00508;
      default:
        return inMs;
    }
  }

  // Pressure conversions (Base: Pascal)
  static double _convertPressure(double value, WeatherUnit from, WeatherUnit to) {
    // 1. Convert to Pascal
    double inPa = value;
    switch (from) {
      case WeatherUnit.pascal:
        break;
      case WeatherUnit.kilopascal:
        inPa = value * 1000;
        break;
      case WeatherUnit.hectopascal:
      case WeatherUnit.millibar:
        inPa = value * 100;
        break;
      case WeatherUnit.bar:
        inPa = value * 100000;
        break;
      case WeatherUnit.atm:
        inPa = value * 101325;
        break;
      case WeatherUnit.psi:
        inPa = value * 6894.75729;
        break;
      case WeatherUnit.mmHg:
        inPa = value * 133.322387415;
        break;
      case WeatherUnit.inHg:
        inPa = value * 3386.389;
        break;
      default:
        break;
    }

    // 2. Convert from Pascal to Target
    switch (to) {
      case WeatherUnit.pascal:
        return inPa;
      case WeatherUnit.kilopascal:
        return inPa / 1000;
      case WeatherUnit.hectopascal:
      case WeatherUnit.millibar:
        return inPa / 100;
      case WeatherUnit.bar:
        return inPa / 100000;
      case WeatherUnit.atm:
        return inPa / 101325;
      case WeatherUnit.psi:
        return inPa / 6894.75729;
      case WeatherUnit.mmHg:
        return inPa / 133.322387415;
      case WeatherUnit.inHg:
        return inPa / 3386.389;
      default:
        return inPa;
    }
  }

  // Length/Depth/Visibility conversions (Base: Meter)
  static double _convertLength(double value, WeatherUnit from, WeatherUnit to) {
    // 1. Convert to Meters
    double inMeters = value;
    switch (from) {
      case WeatherUnit.millimeter:
        inMeters = value / 1000;
        break;
      case WeatherUnit.centimeter:
        inMeters = value / 100;
        break;
      case WeatherUnit.meter:
        break;
      case WeatherUnit.kilometer:
        inMeters = value * 1000;
        break;
      case WeatherUnit.inch:
        inMeters = value * 0.0254;
        break;
      case WeatherUnit.foot:
        inMeters = value * 0.3048;
        break;
      case WeatherUnit.mile:
        inMeters = value * 1609.344;
        break;
      case WeatherUnit.nauticalMile:
        inMeters = value * 1852;
        break;
      case WeatherUnit.yard:
        inMeters = value * 0.9144;
        break;
      case WeatherUnit.fathom:
        inMeters = value * 1.8288;
        break;
      case WeatherUnit.geopotentialMeter:
        inMeters = value;
        break;
      default:
        break;
    }

    // 2. Convert from Meters to Target
    switch (to) {
      case WeatherUnit.millimeter:
        return inMeters * 1000;
      case WeatherUnit.centimeter:
        return inMeters * 100;
      case WeatherUnit.meter:
        return inMeters;
      case WeatherUnit.kilometer:
        return inMeters / 1000;
      case WeatherUnit.inch:
        return inMeters / 0.0254;
      case WeatherUnit.foot:
        return inMeters / 0.3048;
      case WeatherUnit.mile:
        return inMeters / 1609.344;
      case WeatherUnit.nauticalMile:
        return inMeters / 1852;
      case WeatherUnit.yard:
        return inMeters / 0.9144;
      case WeatherUnit.fathom:
        return inMeters / 1.8288;
      case WeatherUnit.geopotentialMeter:
        return inMeters;
      default:
        return inMeters;
    }
  }

  // Solar Radiation conversions (Base: W/m²)
  static double _convertSolarRadiation(double value, WeatherUnit from, WeatherUnit to) {
    double inW = value;
    switch (from) {
      case WeatherUnit.wattPerSquareMeter: break;
      case WeatherUnit.kilowattPerSquareMeter: inW = value * 1000; break;
      case WeatherUnit.milliwattPerSquareCentimeter: inW = value * 10; break;
      case WeatherUnit.btuPerHourSquareFoot: inW = value / 0.316998; break;
      case WeatherUnit.caloriePerSquareCentimeterMinute: inW = value / 0.001433075; break;
      default: break;
    }
    switch (to) {
      case WeatherUnit.wattPerSquareMeter: return inW;
      case WeatherUnit.kilowattPerSquareMeter: return inW / 1000;
      case WeatherUnit.milliwattPerSquareCentimeter: return inW / 10;
      case WeatherUnit.btuPerHourSquareFoot: return inW * 0.316998;
      case WeatherUnit.caloriePerSquareCentimeterMinute: return inW * 0.001433075;
      default: return inW;
    }
  }

  // Time conversions (Base: Second)
  static double _convertTime(double value, WeatherUnit from, WeatherUnit to) {
    double inSeconds = value;
    switch (from) {
      case WeatherUnit.millisecond:
        inSeconds = value / 1000;
        break;
      case WeatherUnit.second:
        break;
      case WeatherUnit.minute:
        inSeconds = value * 60;
        break;
      default:
        break;
    }
    switch (to) {
      case WeatherUnit.millisecond:
        return inSeconds * 1000;
      case WeatherUnit.second:
        return inSeconds;
      case WeatherUnit.minute:
        return inSeconds / 60;
      default:
        return inSeconds;
    }
  }

  // Altitude conversions (Handles Flight Level)
  static double _convertAltitude(double value, WeatherUnit from, WeatherUnit to) {
    double inMeters = value;
    if (from == WeatherUnit.flightLevel) {
      inMeters = (value * 100) * 0.3048; // FL * 100 = feet
    } else {
      inMeters = _convertLength(value, from, WeatherUnit.meter);
    }
    
    if (to == WeatherUnit.flightLevel) {
      double inFeet = inMeters / 0.3048;
      return inFeet / 100;
    } else {
      return _convertLength(inMeters, WeatherUnit.meter, to);
    }
  }

  // Phase 2 Advanced Calculators

  static double calculateDewPoint(double temp, WeatherUnit tempUnit, double rh) {
    double tC = _convertTemperature(temp, tempUnit, WeatherUnit.celsius);
    if (rh <= 0) return tC;
    double alpha = ((17.27 * tC) / (237.7 + tC)) + log(rh / 100.0);
    double dpC = (237.7 * alpha) / (17.27 - alpha);
    return _convertTemperature(dpC, WeatherUnit.celsius, tempUnit);
  }

  static double calculateHeatIndex(double temp, WeatherUnit tempUnit, double rh) {
    double tF = _convertTemperature(temp, tempUnit, WeatherUnit.fahrenheit);
    if (tF < 80.0) {
      double hi = 0.5 * (tF + 61.0 + ((tF - 68.0) * 1.2) + (rh * 0.094));
      if (hi < 80.0) return _convertTemperature(hi, WeatherUnit.fahrenheit, tempUnit);
    }
    
    double c1 = -42.379, c2 = 2.04901523, c3 = 10.14333127, c4 = -0.22475541;
    double c5 = -6.83783e-3, c6 = -5.481717e-2, c7 = 1.22874e-3, c8 = 8.5282e-4, c9 = -1.99e-6;
    
    double hiF = c1 + c2*tF + c3*rh + c4*tF*rh + c5*tF*tF + c6*rh*rh + c7*tF*tF*rh + c8*tF*rh*rh + c9*tF*tF*rh*rh;
    
    if (rh < 13 && tF >= 80 && tF <= 112) {
      hiF -= ((13 - rh) / 4) * sqrt((17 - (tF - 95).abs()) / 17);
    } else if (rh > 85 && tF >= 80 && tF <= 87) {
      hiF += ((rh - 85) / 10) * ((87 - tF) / 5);
    }
    
    return _convertTemperature(hiF, WeatherUnit.fahrenheit, tempUnit);
  }

  static double calculateWindChill(double temp, WeatherUnit tempUnit, double windSpeed, WeatherUnit windUnit) {
    double tF = _convertTemperature(temp, tempUnit, WeatherUnit.fahrenheit);
    double vMph = _convertWindSpeed(windSpeed, windUnit, WeatherUnit.milePerHour);
    
    if (tF > 50 || vMph <= 3) return temp; 
    
    double wcF = 35.74 + (0.6215 * tF) - (35.75 * pow(vMph, 0.16)) + (0.4275 * tF * pow(vMph, 0.16));
    return _convertTemperature(wcF, WeatherUnit.fahrenheit, tempUnit);
  }

  static double calculateWetBulb(double temp, WeatherUnit tempUnit, double rh) {
    double tC = _convertTemperature(temp, tempUnit, WeatherUnit.celsius);
    if (rh < 0) rh = 0;
    if (rh > 100) rh = 100;
    double twC = tC * atan(0.151977 * sqrt(rh + 8.313659)) + 
                 atan(tC + rh) - 
                 atan(rh - 1.676331) + 
                 0.00391838 * pow(rh, 1.5) * atan(0.023101 * rh) - 
                 4.686035;
    return _convertTemperature(twC, WeatherUnit.celsius, tempUnit);
  }

  static double calculateAdvancedHumidity(
      double value, WeatherUnit from, WeatherUnit to, double tempC, double pressureHpa) {
    if (from == to) return value;
    
    double rh = value; 
    double eS = 6.112 * exp((17.67 * tempC) / (tempC + 243.5));
    
    switch (from) {
      case WeatherUnit.relativeHumidity:
        rh = value;
        break;
      case WeatherUnit.absoluteHumidity:
        double eActual = (value * (tempC + 273.15)) / 2.1674;
        rh = (eActual / eS) * 100;
        break;
      case WeatherUnit.specificHumidity:
        double eActualSh = (value * pressureHpa) / (622.0 + 0.378 * value);
        rh = (eActualSh / eS) * 100;
        break;
      case WeatherUnit.mixingRatio:
        double eActualMr = (value * pressureHpa) / (622.0 + value);
        rh = (eActualMr / eS) * 100;
        break;
      default:
        return value;
    }
    
    double e = eS * (rh / 100.0);
    switch (to) {
      case WeatherUnit.relativeHumidity:
        return rh;
      case WeatherUnit.absoluteHumidity:
        return (e * 2.1674) / (tempC + 273.15);
      case WeatherUnit.specificHumidity:
        return (622.0 * e) / (pressureHpa - 0.378 * e);
      case WeatherUnit.mixingRatio:
        return (622.0 * e) / (pressureHpa - e);
      default:
        return rh;
    }
  }

  // Air Density
  static double _convertDensity(double value, WeatherUnit from, WeatherUnit to) {
    double inKgM3 = value;
    switch (from) {
      case WeatherUnit.kilogramPerCubicMeter: break;
      case WeatherUnit.gramPerCubicCentimeter: inKgM3 = value * 1000.0; break;
      case WeatherUnit.gramPerLiter: inKgM3 = value; break;
      case WeatherUnit.poundPerCubicFoot: inKgM3 = value * 16.018463; break;
      default: break;
    }
    
    switch (to) {
      case WeatherUnit.kilogramPerCubicMeter: return inKgM3;
      case WeatherUnit.gramPerCubicCentimeter: return inKgM3 / 1000.0;
      case WeatherUnit.gramPerLiter: return inKgM3;
      case WeatherUnit.poundPerCubicFoot: return inKgM3 / 16.018463;
      default: return inKgM3;
    }
  }

  // Water Vapor Content
  static double _convertWaterVapor(double value, WeatherUnit from, WeatherUnit to) {
    double inGm3 = value;
    double rho = 1.225; // Standard air density

    switch (from) {
      case WeatherUnit.absoluteHumidity: inGm3 = value; break;
      case WeatherUnit.kilogramPerCubicMeter: inGm3 = value * 1000.0; break;
      case WeatherUnit.milligramPerLiter: inGm3 = value; break;
      case WeatherUnit.specificHumidity: 
      case WeatherUnit.mixingRatio: 
        inGm3 = value * rho; break;
      default: break;
    }

    switch (to) {
      case WeatherUnit.absoluteHumidity: return inGm3;
      case WeatherUnit.kilogramPerCubicMeter: return inGm3 / 1000.0;
      case WeatherUnit.milligramPerLiter: return inGm3;
      case WeatherUnit.specificHumidity:
      case WeatherUnit.mixingRatio:
        return inGm3 / rho;
      default: return inGm3;
    }
  }

  // Lapse Rate
  static double _convertLapseRate(double value, WeatherUnit from, WeatherUnit to) {
    double inCKm = value;
    switch (from) {
      case WeatherUnit.celsiusPerKm:
      case WeatherUnit.kelvinPerKm:
        break;
      case WeatherUnit.fahrenheitPer1000ft:
        inCKm = value / 0.54864;
        break;
      default: break;
    }
    
    switch (to) {
      case WeatherUnit.celsiusPerKm:
      case WeatherUnit.kelvinPerKm:
        return inCKm;
      case WeatherUnit.fahrenheitPer1000ft:
        return inCKm * 0.54864;
      default: return inCKm;
    }
  }

  // Air Quality
  static final List<List<double>> _pm25Breakpoints = [
    [0.0, 12.0, 0, 50],
    [12.1, 35.4, 51, 100],
    [35.5, 55.4, 101, 150],
    [55.5, 150.4, 151, 200],
    [150.5, 250.4, 201, 300],
    [250.5, 350.4, 301, 400],
    [350.5, 500.4, 401, 500],
  ];

  static final List<List<double>> _pm10Breakpoints = [
    [0, 54, 0, 50],
    [55, 154, 51, 100],
    [155, 254, 101, 150],
    [255, 354, 151, 200],
    [355, 424, 201, 300],
    [425, 504, 301, 400],
    [505, 604, 401, 500],
  ];

  static double _calculateAQI(double c, List<List<double>> breakpoints) {
    for (var bp in breakpoints) {
      if (c >= bp[0] && c <= bp[1]) {
        return ((bp[3] - bp[2]) / (bp[1] - bp[0])) * (c - bp[0]) + bp[2];
      }
    }
    var last = breakpoints.last;
    return ((last[3] - last[2]) / (last[1] - last[0])) * (c - last[0]) + last[2];
  }

  static double _calculateConcFromAQI(double aqi, List<List<double>> breakpoints) {
    for (var bp in breakpoints) {
      if (aqi >= bp[2] && aqi <= bp[3]) {
        return ((aqi - bp[2]) * (bp[1] - bp[0]) / (bp[3] - bp[2])) + bp[0];
      }
    }
    var last = breakpoints.last;
    return ((aqi - last[2]) * (last[1] - last[0]) / (last[3] - last[2])) + last[0];
  }

  static double convertAqi(double value, WeatherUnit from, WeatherUnit to) {
    if (from == to) return value;
    
    if (from == WeatherUnit.aqi) {
      if (to == WeatherUnit.pm25) return _calculateConcFromAQI(value, _pm25Breakpoints);
      if (to == WeatherUnit.pm10) return _calculateConcFromAQI(value, _pm10Breakpoints);
    } else if (from == WeatherUnit.pm25) {
      if (to == WeatherUnit.aqi) return _calculateAQI(value, _pm25Breakpoints);
      if (to == WeatherUnit.pm10) return double.nan;
    } else if (from == WeatherUnit.pm10) {
      if (to == WeatherUnit.aqi) return _calculateAQI(value, _pm10Breakpoints);
      if (to == WeatherUnit.pm25) return double.nan;
    }
    return double.nan;
  }

  // Concentration
  static double convertConcentration(double value, WeatherUnit from, WeatherUnit to, double mw) {
    if (from == to) return value;
    
    bool isFromVol = from == WeatherUnit.ppm || from == WeatherUnit.ppb || from == WeatherUnit.ppt;
    bool isToVol = to == WeatherUnit.ppm || to == WeatherUnit.ppb || to == WeatherUnit.ppt;

    if (isFromVol && isToVol) {
      double inPpb = value;
      if (from == WeatherUnit.ppm) inPpb = value * 1000.0;
      else if (from == WeatherUnit.ppt) inPpb = value / 1000.0;
      
      if (to == WeatherUnit.ppm) return inPpb / 1000.0;
      else if (to == WeatherUnit.ppt) return inPpb * 1000.0;
      return inPpb;
    }

    bool isFromMass = !isFromVol;
    bool isToMass = !isToVol;

    if (isFromMass && isToMass) {
      double inUg = value;
      if (from == WeatherUnit.milligramPerCubicMeter) inUg = value * 1000.0;
      else if (from == WeatherUnit.nanogramPerCubicMeter) inUg = value / 1000.0;
      
      if (to == WeatherUnit.milligramPerCubicMeter) return inUg / 1000.0;
      else if (to == WeatherUnit.nanogramPerCubicMeter) return inUg * 1000.0;
      return inUg;
    }

    if (mw <= 0) return double.nan; 

    if (isFromVol) {
      double ppm = value;
      if (from == WeatherUnit.ppb) ppm = value / 1000.0;
      else if (from == WeatherUnit.ppt) ppm = value / 1e6;

      double mgm3 = ppm * (mw / 24.45);
      
      if (to == WeatherUnit.milligramPerCubicMeter) return mgm3;
      else if (to == WeatherUnit.microgramPerCubicMeter) return mgm3 * 1000.0;
      else return mgm3 * 1e6;
    } else {
      double mgm3 = value;
      if (from == WeatherUnit.microgramPerCubicMeter) mgm3 = value / 1000.0;
      else if (from == WeatherUnit.nanogramPerCubicMeter) mgm3 = value / 1e6;

      double ppm = mgm3 * (24.45 / mw);

      if (to == WeatherUnit.ppm) return ppm;
      else if (to == WeatherUnit.ppb) return ppm * 1000.0;
      else return ppm * 1e6;
    }
  }
}
