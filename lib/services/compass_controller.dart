import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';
import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CompassController extends GetxController {
  // Compass Data
  RxDouble heading = 0.0.obs;
  RxString cardinalDirection = 'N'.obs;
  RxBool hasCompass = true.obs;

  // Sensor Data (Bubble Level & Magnetometer)
  RxDouble pitch = 0.0.obs; // Tilt front/back
  RxDouble roll = 0.0.obs;  // Tilt left/right
  RxDouble magneticField = 0.0.obs; // microteslas

  StreamSubscription? _compassSub;
  StreamSubscription? _accelerometerSub;
  StreamSubscription? _magnetometerSub;

  @override
  void onInit() {
    super.onInit();
    _initCompass();
    _initSensors();
  }

  @override
  void onClose() {
    _compassSub?.cancel();
    _accelerometerSub?.cancel();
    _magnetometerSub?.cancel();
    super.onClose();
  }

  void _initCompass() {
    try {
      if (FlutterCompass.events != null) {
        _compassSub = FlutterCompass.events!.listen((CompassEvent event) {
          if (event.heading != null) {
            double h = event.heading!;
            if (h < 0) h += 360;
            
            heading.value = h;
            cardinalDirection.value = _getCardinalDirection(h);
          }
        }, onError: (error) {
          hasCompass.value = false;
        });
      } else {
        hasCompass.value = false;
      }
    } catch (e) {
      hasCompass.value = false;
    }
  }

  void _initSensors() {
    _accelerometerSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      double x = event.x;
      double y = event.y;
      double z = event.z;
      
      double pitchRad = math.atan2(y, math.sqrt(x * x + z * z));
      double rollRad = math.atan2(-x, z);
      
      pitch.value = pitchRad * 180 / math.pi;
      roll.value = rollRad * 180 / math.pi;
    });

    _magnetometerSub = magnetometerEventStream().listen((MagnetometerEvent event) {
      double strength = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      magneticField.value = strength;
    });
  }

  String _getCardinalDirection(double heading) {
    heading = heading % 360;
    if (heading >= 337.5 || heading < 22.5) return 'N';
    if (heading >= 22.5 && heading < 67.5) return 'NE';
    if (heading >= 67.5 && heading < 112.5) return 'E';
    if (heading >= 112.5 && heading < 157.5) return 'SE';
    if (heading >= 157.5 && heading < 202.5) return 'S';
    if (heading >= 202.5 && heading < 247.5) return 'SW';
    if (heading >= 247.5 && heading < 292.5) return 'W';
    if (heading >= 292.5 && heading < 337.5) return 'NW';
    return 'N';
  }
}
