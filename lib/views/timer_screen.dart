import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:weather/services/timer_controller.dart';
import 'package:weather/utils/app_colors.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({Key? key}) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    
    String hours = duration.inHours > 0 ? "${twoDigits(duration.inHours)}:" : "";
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    
    if (duration.inHours > 0) {
      return "$hours$minutes:$seconds";
    } else {
      return "$minutes:$seconds";
    }
  }

  @override
  Widget build(BuildContext context) {
    final TimerController controller = Get.put(TimerController());

    final List<Duration> presets = [
      const Duration(minutes: 1),
      const Duration(minutes: 3),
      const Duration(minutes: 5),
      const Duration(minutes: 10),
      const Duration(minutes: 15),
      const Duration(minutes: 30),
      const Duration(hours: 1),
    ];

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "TIMER",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Timer Display or Picker
            Expanded(
              flex: 6,
              child: Obx(() {
                if (controller.isRunning.value || controller.isPaused.value) {
                  // Show Countdown with Progress Indicator
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 280,
                              height: 280,
                              child: CircularProgressIndicator(
                                value: controller.progress,
                                strokeWidth: 8,
                                backgroundColor: AppColors.divider,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _formatDuration(controller.remainingDuration.value),
                              style: const TextStyle(
                                fontSize: 72,
                                fontWeight: FontWeight.w300,
                                color: AppColors.textPrimary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 50),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Completed",
                                    style: TextStyle(color: AppColors.secondaryText, fontSize: 14, fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    "Remaining",
                                    style: TextStyle(color: AppColors.secondaryText, fontSize: 14, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: 1.0 - controller.progress,
                                  minHeight: 10,
                                  backgroundColor: AppColors.divider,
                                  color: AppColors.primaryAccent,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${((1.0 - controller.progress) * 100).toInt()}%",
                                    style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  Text(
                                    "${100 - ((1.0 - controller.progress) * 100).toInt()}%",
                                    style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Setup Mode: Presets and Custom Picker
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Presets List
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Presets",
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 45,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: presets.length,
                          itemBuilder: (context, index) {
                            final preset = presets[index];
                            final isSelected = controller.selectedDuration.value == preset;
                            
                            String label;
                            if (preset.inHours > 0) {
                              label = "${preset.inHours} hr";
                            } else {
                              label = "${preset.inMinutes} min";
                            }

                            return GestureDetector(
                              onTap: () {
                                controller.setDurationFromPreset(preset);
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primaryBlue : AppColors.containerBackground,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary.withOpacity(0.1),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppColors.textPrimary,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Custom Picker
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Custom",
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 220,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.textSecondary.withOpacity(0.1)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        // Use ValueKey to force rebuild picker when selectedDuration changes externally
                        child: CupertinoTheme(
                          data: const CupertinoThemeData(
                            brightness: Brightness.dark,
                            textTheme: CupertinoTextThemeData(
                              pickerTextStyle: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 22,
                              ),
                            ),
                          ),
                          child: CupertinoTimerPicker(
                            key: ValueKey<int>(controller.pickerKey.value),
                            mode: CupertinoTimerPickerMode.hms,
                            initialTimerDuration: controller.selectedDuration.value,
                            onTimerDurationChanged: (Duration changedTimer) {
                              controller.setDuration(changedTimer);
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                }
              }),
            ),

            // Controls
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel Button
                    Obx(() {
                      final isRunningOrPaused = controller.isRunning.value || controller.isPaused.value;
                      
                      return _buildControlButton(
                        title: 'Cancel',
                        backgroundColor: AppColors.containerBackground,
                        textColor: isRunningOrPaused ? AppColors.textPrimary : AppColors.textSecondary.withOpacity(0.5),
                        onTap: isRunningOrPaused ? () => controller.cancelTimer() : null,
                      );
                    }),
                    
                    // Start / Pause / Resume Button
                    Obx(() {
                      final isRunning = controller.isRunning.value;
                      final isPaused = controller.isPaused.value;
                      final hasTime = controller.selectedDuration.value.inSeconds > 0;
                      
                      String title = 'Start';
                      Color bgColor = Colors.green.withOpacity(0.1);
                      Color txtColor = Colors.green;
                      VoidCallback? action = hasTime ? () => controller.startTimer() : null;

                      if (isRunning) {
                        title = 'Pause';
                        bgColor = Colors.orange.withOpacity(0.1);
                        txtColor = Colors.orange;
                        action = () => controller.pauseTimer();
                      } else if (isPaused) {
                        title = 'Resume';
                        bgColor = Colors.green.withOpacity(0.1);
                        txtColor = Colors.green;
                        action = () => controller.resumeTimer();
                      }
                      
                      if (!hasTime && !isRunning && !isPaused) {
                         bgColor = AppColors.containerBackground;
                         txtColor = AppColors.textSecondary.withOpacity(0.5);
                      }

                      return _buildControlButton(
                        title: title,
                        backgroundColor: bgColor,
                        textColor: txtColor,
                        onTap: action,
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required String title,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
