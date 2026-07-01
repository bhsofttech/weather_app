import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather/services/compass_controller.dart';
import 'package:weather/utils/app_colors.dart';

class CompassScreen extends StatelessWidget {
  const CompassScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CompassController controller = Get.put(CompassController());

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "ADVANCED COMPASS",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity, // Ensures complete centering
          child: Obx(() {
            if (!controller.hasCompass.value) {
              return const Center(
                child: Text(
                  "Device does not have a compass sensor.",
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
              );
            }

            final double heading = controller.heading.value;
            final String cardinal = controller.cardinalDirection.value;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  
                  // Digital Readout
                  Container(
                    width: 280, // Fixed width for symmetry
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.textSecondary.withOpacity(0.1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          "${heading.toStringAsFixed(0)}°",
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          cardinal,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Compass Dial & Bubble Level
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // The Rotating Dial
                      Transform.rotate(
                        angle: -heading * (math.pi / 180),
                        child: SizedBox(
                          width: 300,
                          height: 300,
                          child: CustomPaint(
                            painter: CompassDialPainter(),
                          ),
                        ),
                      ),
                      
                      // Level Indicator Base (Crosshair)
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.textSecondary.withOpacity(0.3), width: 1.5),
                        ),
                      ),
                      
                      // Moving Bubble based on Pitch & Roll
                      // Assuming a max tilt of 45 degrees before it hits the edge (radius 20)
                      Transform.translate(
                        offset: Offset(
                          (controller.roll.value.clamp(-45, 45) / 45) * 20, 
                          (controller.pitch.value.clamp(-45, 45) / 45) * 20
                        ),
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (controller.pitch.value.abs() < 2 && controller.roll.value.abs() < 2) 
                                ? Colors.green // Perfectly flat
                                : Colors.amber, // Tilted
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Fixed Top Indicator (Red Triangle)
                      Positioned(
                        top: -15, // Raised slightly outside the dial
                        child: CustomPaint(
                          size: const Size(20, 20),
                          painter: IndicatorPainter(),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Advanced Data Display
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.containerBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: _buildDataColumn(
                        "MAGNETIC FIELD",
                        "${controller.magneticField.value.toStringAsFixed(1)} μT",
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDataColumn(String title, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class CompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintTick = Paint()
      ..strokeCap = StrokeCap.round;

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < 360; i += 2) {
      bool isCardinal = i % 90 == 0;
      bool isLargeTick = i % 30 == 0;
      bool isMediumTick = i % 10 == 0;

      double tickLength = 8.0;
      if (isCardinal) {
        tickLength = 20.0;
        paintTick.strokeWidth = 3.0;
        paintTick.color = i == 0 ? Colors.red : AppColors.textPrimary;
      } else if (isLargeTick) {
        tickLength = 16.0;
        paintTick.strokeWidth = 2.0;
        paintTick.color = AppColors.textPrimary;
      } else if (isMediumTick) {
        tickLength = 12.0;
        paintTick.strokeWidth = 1.5;
        paintTick.color = AppColors.textSecondary;
      } else {
        paintTick.strokeWidth = 1.0;
        paintTick.color = AppColors.textSecondary.withOpacity(0.5);
      }

      final angle = (i - 90) * (math.pi / 180); 
      
      final outerPoint = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      
      final innerPoint = Offset(
        center.dx + (radius - tickLength) * math.cos(angle),
        center.dy + (radius - tickLength) * math.sin(angle),
      );

      canvas.drawLine(innerPoint, outerPoint, paintTick);

      if (isLargeTick) {
        String text = "";
        if (i == 0) text = "N";
        else if (i == 90) text = "E";
        else if (i == 180) text = "S";
        else if (i == 270) text = "W";
        else text = i.toString();

        textPainter.text = TextSpan(
          text: text,
          style: TextStyle(
            color: i == 0 ? Colors.red : AppColors.textPrimary,
            fontSize: isCardinal ? 24 : 14,
            fontWeight: isCardinal ? FontWeight.bold : FontWeight.normal,
          ),
        );
        textPainter.layout();
        
        final textRadius = radius - 35; 
        final textCenter = Offset(
          center.dx + textRadius * math.cos(angle),
          center.dy + textRadius * math.sin(angle),
        );

        canvas.save();
        canvas.translate(textCenter.dx, textCenter.dy);
        canvas.rotate(angle + math.pi / 2);
        
        textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class IndicatorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, size.height); 
    path.lineTo(size.width, 0); 
    path.lineTo(0, 0); 
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
