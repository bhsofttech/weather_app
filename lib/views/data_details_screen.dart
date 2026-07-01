import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:weather/services/update_controller.dart';
import 'package:weather/utils/app_colors.dart';
import 'package:weather/views/data_widget.dart';

class DataDetailsScreen extends StatefulWidget {
  final String endPoint;
  final String title;
  const DataDetailsScreen({
    super.key,
    required this.endPoint,
    required this.title,
  });

  @override
  State<DataDetailsScreen> createState() => _DataDetailsScreenState();
}

class _DataDetailsScreenState extends State<DataDetailsScreen> {
  final UpdateController _updateController = Get.find();

  DateTime? current_date;
  @override
  void initState() {
    super.initState();
    current_date = DateTime.now();
    callApi();
  }

  Future<void> callApi() async {
    await _updateController.getData(widget.endPoint);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.title.toUpperCase(),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          return _updateController.showDataLoading.value
              ? Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(
                    left: 5.0,
                    right: 5.0,
                    top: 6.0,
                    bottom: 20.0,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(child: SizedBox()), // Balances the center alignment
                            const DateTimeWidget(),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.swipe_left,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    "Swipe left for more",
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      color: AppColors.textSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8.0),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.1,
                              ),
                              width: 1.0,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Fixed Column
                              Table(
                                defaultColumnWidth:
                                    const IntrinsicColumnWidth(),
                                border: TableBorder(
                                  right: BorderSide(
                                    color: AppColors.textSecondary.withValues(
                                      alpha: 0.1,
                                    ),
                                    width: 1.0,
                                  ),
                                  horizontalInside: BorderSide(
                                    color: AppColors.textSecondary.withValues(
                                      alpha: 0.1,
                                    ),
                                    width: 1.0,
                                  ),
                                ),
                                children: _updateController.getdata
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                      int i = entry.key;
                                      var data = entry.value;
                                      bool isHeader = i == 0;
                                      return TableRow(
                                        decoration: BoxDecoration(
                                          color: isHeader
                                              ? AppColors.scaffoldBackground
                                              : AppColors.cardBackground,
                                        ),
                                        children: [
                                          _buildTableCell(
                                            data.one,
                                            isHeader,
                                            alignment: Alignment.centerLeft,
                                          ),
                                        ],
                                      );
                                    })
                                    .toList(),
                              ),
                              // Scrollable Columns
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Table(
                                    defaultColumnWidth:
                                        const IntrinsicColumnWidth(),
                                    border: TableBorder(
                                      horizontalInside: BorderSide(
                                        color: AppColors.textSecondary
                                            .withValues(alpha: 0.1),
                                        width: 1.0,
                                      ),
                                    ),
                                    children: _updateController.getdata
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                          int i = entry.key;
                                          var data = entry.value;
                                          bool isHeader = i == 0;
                                          return TableRow(
                                            decoration: BoxDecoration(
                                              color: isHeader
                                                  ? AppColors.scaffoldBackground
                                                  : AppColors.cardBackground,
                                            ),
                                            children: [
                                              _buildTableCell(
                                                data.two,
                                                isHeader,
                                              ),
                                              _buildTableCell(
                                                data.three,
                                                isHeader,
                                              ),
                                              _buildTableCell(
                                                data.four,
                                                isHeader,
                                              ),
                                              _buildTableCell(
                                                data.five,
                                                isHeader,
                                              ),
                                              _buildTableCell(
                                                data.six,
                                                isHeader,
                                              ),
                                            ],
                                          );
                                        })
                                        .toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
        }),
      ),
    );
  }

  Widget _buildTableCell(
    String title,
    bool isHeader, {
    Alignment alignment = Alignment.center,
  }) {
    if (title.isEmpty) {
      return const SizedBox(height: 48.0);
    }
    return Container(
      height: 48.0,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: isHeader ? FontWeight.bold : FontWeight.w500,
          fontSize: isHeader ? 13 : 14,
          color: isHeader ? AppColors.textSecondary : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget tableRow({required String name}) {
    return SizedBox(
      height: 40,
      child: Center(
        child: Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }
}
