import 'package:flutter/material.dart';
import 'package:weather/utils/app_colors.dart';

class UVIndexReferenceView extends StatelessWidget {
  const UVIndexReferenceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'UV Index',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Center(
              child: Column(
                children: [
                  Icon(Icons.wb_sunny, size: 64, color: Colors.orange),
                  SizedBox(height: 16),
                  Text(
                    'UV Index Reference Guide',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildUvCard(
              range: '0 - 2',
              level: 'Low',
              color: Colors.green,
              description: 'Minimal danger from the sun\'s UV rays for the average person.',
              protection: 'Wear sunglasses on bright days. If outside for more than one hour, cover up and use sunscreen.',
            ),
            const SizedBox(height: 16),
            _buildUvCard(
              range: '3 - 5',
              level: 'Moderate',
              color: Colors.yellow.shade700,
              description: 'Low risk of harm from unprotected sun exposure.',
              protection: 'Stay in shade near midday when the sun is strongest. Wear protective clothing, a wide-brimmed hat, and UV-blocking sunglasses. Apply broad spectrum SPF 15+ sunscreen.',
            ),
            const SizedBox(height: 16),
            _buildUvCard(
              range: '6 - 7',
              level: 'High',
              color: Colors.orange,
              description: 'High risk of harm from unprotected sun exposure. Protection against skin and eye damage is needed.',
              protection: 'Reduce time in the sun between 10 a.m. and 4 p.m. Seek shade and wear protective clothing, a wide-brimmed hat, and UV-blocking sunglasses.',
            ),
            const SizedBox(height: 16),
            _buildUvCard(
              range: '8 - 10',
              level: 'Very High',
              color: Colors.red,
              description: 'Very high risk of harm from unprotected sun exposure. Unprotected skin and eyes will be damaged and can burn quickly.',
              protection: 'Minimize sun exposure between 10 a.m. and 4 p.m. If outdoors, seek shade and wear protective clothing, a wide-brimmed hat, and UV-blocking sunglasses.',
            ),
            const SizedBox(height: 16),
            _buildUvCard(
              range: '11+',
              level: 'Extreme',
              color: Colors.purple,
              description: 'Extreme risk of harm from unprotected sun exposure. Unprotected skin and eyes can burn in minutes.',
              protection: 'Try to avoid sun exposure between 10 a.m. and 4 p.m. If outdoors, seek shade and wear protective clothing, a wide-brimmed hat, and UV-blocking sunglasses.',
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildUvCard({
    required String range,
    required String level,
    required Color color,
    required String description,
    required String protection,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.containerBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  level,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color.withOpacity(0.9), // Darker shade for text
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    range,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Protection:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  protection,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
