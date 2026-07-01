import 'dart:async';
import 'package:get/get.dart';

class TimerController extends GetxController {
  Rx<Duration> selectedDuration = const Duration(minutes: 5).obs; // Default 5 mins
  Rx<Duration> remainingDuration = const Duration(minutes: 5).obs;
  
  RxBool isRunning = false.obs;
  RxBool isPaused = false.obs;
  RxInt pickerKey = 0.obs;

  Timer? _timer;

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void setDuration(Duration duration) {
    if (isRunning.value && !isPaused.value) return; // Don't change if running actively
    selectedDuration.value = duration;
    remainingDuration.value = duration;
    isPaused.value = false;
    isRunning.value = false;
  }

  void setDurationFromPreset(Duration duration) {
    setDuration(duration);
    pickerKey.value++; // Force rebuild of picker only when a preset is selected
  }

  void startTimer() {
    if (remainingDuration.value.inSeconds > 0) {
      isRunning.value = true;
      isPaused.value = false;
      _timer?.cancel(); // Cancel any existing timer
      _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        // Use 100ms for smoother progress bar updates, though we only care about seconds for display
        if (remainingDuration.value.inMilliseconds > 0) {
          remainingDuration.value = remainingDuration.value - const Duration(milliseconds: 100);
        } else {
          timer.cancel();
          isRunning.value = false;
          isPaused.value = false;
          remainingDuration.value = Duration.zero;
          
          // Show completion dialog or snackbar
          Get.snackbar(
            "Timer Complete",
            "Your timer has finished!",
            snackPosition: SnackPosition.TOP,
          );
        }
      });
    }
  }

  void pauseTimer() {
    _timer?.cancel();
    isPaused.value = true;
  }

  void resumeTimer() {
    startTimer();
  }

  void cancelTimer() {
    _timer?.cancel();
    isRunning.value = false;
    isPaused.value = false;
    remainingDuration.value = selectedDuration.value; // Reset to original selected
  }
  
  double get progress {
    if (selectedDuration.value.inMilliseconds == 0) return 0.0;
    return remainingDuration.value.inMilliseconds / selectedDuration.value.inMilliseconds;
  }
}
