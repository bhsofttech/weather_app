import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/views/age_calculator_screen.dart';
import 'package:weather/views/compass_screen.dart';
import 'package:weather/views/data_details_screen.dart';
import 'package:weather/views/stopwatch_screen.dart';
import 'package:weather/views/sunrise_sunset_screen.dart';
import 'package:weather/views/time_zone_screen.dart';
import 'package:weather/views/timer_screen.dart';
import 'package:weather/views/unit_conveter.dart';
import 'package:weather/views/world_clock_view.dart';
import 'package:weather/views/weather_converter_dashboard_view.dart';

class ToolsView extends StatefulWidget {
  const ToolsView({super.key});

  @override
  State<ToolsView> createState() => _ToolsViewState();
}

class _ToolsViewState extends State<ToolsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Tools',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          // physics: const BouncingScrollPhysics(
          //   parent: AlwaysScrollableScrollPhysics(),
          // ),
          slivers: [
            // SliverPadding(
            //   padding: const EdgeInsets.symmetric(horizontal: 10),
            //   sliver: DecoratedSliver(
            //     decoration: BoxDecoration(
            //       color: const Color(0xFFE9EDF5),
            //       borderRadius: BorderRadius.circular(8),
            //     ),
            //     sliver: SliverPadding(
            //       padding: const EdgeInsets.symmetric(
            //         horizontal: 6,
            //         vertical: 6,
            //       ),
            //       sliver: SliverGrid.count(
            //         crossAxisCount: 4,
            //         mainAxisSpacing: 6,
            //         crossAxisSpacing: 6,
            //         childAspectRatio: 1.0,
            //         children: [
            //           _buildOptionCard(
            //             title: 'Average',
            //             icon: Icons.analytics,
            //             iconColor: Colors.amber[700]!,
            //             onTap: () {
            //               Get.to(() => AverageScreen());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'USA Gas',
            //             icon: Icons.local_gas_station,
            //             iconColor: Colors.teal,
            //             onTap: () {
            //               Get.to(() => GasPrice());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'Natural Gas',
            //             icon: Icons.whatshot_rounded,
            //             iconColor: Colors.deepOrange,
            //             onTap: () {
            //               Get.to(() => NaturalGasListScreen());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'USA EV',
            //             icon: Icons.ev_station,
            //             iconColor: Colors.blueAccent,
            //             onTap: () {
            //               Get.to(() => EvPrice());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'USA Crude',
            //             icon: Icons.oil_barrel,
            //             iconColor: Colors.brown[600]!,
            //             onTap: () {
            //               Get.to(() => CrudeOilPricesScreen());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'Diesel',
            //             icon: Icons.local_shipping,
            //             iconColor: Colors.orange,
            //             onTap: () {
            //               Get.to(() => DesialPrice());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'Electricity',
            //             icon: Icons.electric_bolt,
            //             iconColor: Colors.yellow[700]!,
            //             onTap: () {
            //               Get.to(() => ElectricityListScreen());
            //             },
            //           ),
            //           _buildOptionCard(
            //             title: 'International\nCrude',
            //             icon: Icons.public,
            //             iconColor: Colors.indigo,
            //             onTap: () {
            //               Get.to(() => InterNationalCrudeOilPrice());
            //             },
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(10, 12, 10, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Additional Data',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              sliver: DecoratedSliver(
                decoration: BoxDecoration(
                  color: AppColors.containerBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                sliver: SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  sliver: SliverGrid.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.0,
                    children: [
                      _buildOptionCard(
                        title: 'Currencies',
                        icon: Icons.currency_exchange,
                        iconColor: Colors.green,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "World Currencies Price",
                            endPoint: "https://tradingeconomics.com/currencies",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Crypto',
                        icon: Icons.currency_bitcoin,
                        iconColor: Colors.orange,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "World Crypto Price",
                            endPoint: "https://tradingeconomics.com/crypto",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Bonds',
                        icon: Icons.article,
                        iconColor: Colors.blueGrey,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "World Bonds",
                            endPoint: "https://tradingeconomics.com/bonds",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'GDP Growth',
                        icon: Icons.trending_up,
                        iconColor: Colors.greenAccent[700]!,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "GDP Growth Rate By Country",
                            endPoint:
                                "https://tradingeconomics.com/country-list/gdp-growth-rate?continent=world",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Employment',
                        icon: Icons.work,
                        iconColor: Colors.brown,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Employment Rate",
                            endPoint:
                                "https://tradingeconomics.com/country-list/employment-rate",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Unemployment',
                        icon: Icons.work_off,
                        iconColor: Colors.redAccent,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Unemployment Rate",
                            endPoint:
                                "https://tradingeconomics.com/country-list/unemployment-rate?continent=world",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Minimum Wages',
                        icon: Icons.attach_money,
                        iconColor: Colors.green,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Minimum Wages",
                            endPoint:
                                "https://tradingeconomics.com/country-list/minimum-wages",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Central Bank\nBalance Sheet',
                        icon: Icons.account_balance,
                        iconColor: Colors.indigo,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Central Bank Balance Sheet",
                            endPoint:
                                "https://tradingeconomics.com/country-list/central-bank-balance-sheet",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Foreign Exchange',
                        icon: Icons.swap_horiz,
                        iconColor: Colors.blue,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Foreign Exchange Reserves",
                            endPoint:
                                "https://tradingeconomics.com/country-list/foreign-exchange-reserves",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Crude Oil\nProduction',
                        icon: Icons.factory,
                        iconColor: Colors.grey[800]!,
                        onTap: () => DataDetailsScreen(
                          title: "Crude Oil Production",
                          endPoint:
                              "https://tradingeconomics.com/country-list/crude-oil-production",
                        ),
                      ),
                      _buildOptionCard(
                        title: 'Gold\nReserves',
                        icon: Icons.monetization_on,
                        iconColor: Colors.amber[700]!,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "Gold Reserves",
                            endPoint:
                                "https://tradingeconomics.com/country-list/gold-reserves",
                          ),
                        ),
                      ),
                      _buildOptionCard(
                        title: 'GDP Per Capita',
                        icon: Icons.person,
                        iconColor: Colors.lightBlue,
                        onTap: () => Get.to(
                          () => const DataDetailsScreen(
                            title: "GDP Per Capita",
                            endPoint:
                                "https://tradingeconomics.com/country-list/gdp-per-capita",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(10, 12, 10, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Tools',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              sliver: DecoratedSliver(
                decoration: BoxDecoration(
                  color: AppColors.containerBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                sliver: SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  sliver: SliverGrid.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.0,
                    children: [
                      _buildOptionCard(
                        title: 'Clock',
                        icon: Icons.access_time,
                        iconColor: Colors.blueAccent,
                        onTap: () {
                          Get.to(() => const WorldClockView());
                        },
                      ),
                      _buildOptionCard(
                        title: 'StopWatch',
                        icon: Icons.timer,
                        iconColor: Colors.redAccent,
                        onTap: () {
                          Get.to(() => const StopwatchPage());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Timer',
                        icon: Icons.hourglass_bottom,
                        iconColor: Colors.orange,
                        onTap: () {
                          Get.to(() => const TimerScreen());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Compass',
                        icon: Icons.explore,
                        iconColor: Colors.teal,
                        onTap: () {
                          Get.to(() => const CompassScreen());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Age \nCalculator',
                        icon: Icons.cake,
                        iconColor: Colors.purple,
                        onTap: () {
                          Get.to(() => const AgeCalculatorScreen());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Unit \nConverter',
                        icon: Icons.sync_alt,
                        iconColor: Colors.deepOrange,
                        onTap: () {
                          Get.to(() => UnitConverterApp());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Time Zone',
                        icon: Icons.public,
                        iconColor: Colors.indigoAccent,
                        onTap: () {
                          Get.to(() => TimeZoneConverterScreen());
                        },
                      ),
                      _buildOptionCard(
                        title: 'Sunrise /\nSunset',
                        icon: Icons.wb_twilight,
                        iconColor: Colors.orange,
                        onTap: () {
                          Get.to(() => SunriseSunsetScreen());
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, color: iconColor),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
