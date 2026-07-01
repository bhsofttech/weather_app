import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:weather/utils/app_colors.dart';

class TimeZoneConverterScreen extends StatefulWidget {
  const TimeZoneConverterScreen({super.key});

  @override
  State<TimeZoneConverterScreen> createState() =>
      _TimeZoneConverterScreenState();
}

class _TimeZoneConverterScreenState extends State<TimeZoneConverterScreen> {
  bool _isInitialized = false;
  Timer? _timer;
  DateTime _currentLocalTime = DateTime.now();

  String _sourceLocation = 'Asia/Kolkata';
  String _destLocation = 'America/New_York';

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  List<String> _allZones = [];

  final List<String> _popularZones = [
    'Asia/Kolkata',
    'America/New_York',
    'Europe/London',
    'Asia/Dubai',
    'Asia/Singapore',
    'Asia/Tokyo',
    'Australia/Sydney',
    'Europe/Berlin',
    'America/Toronto',
    'UTC',
  ];

  @override
  void initState() {
    super.initState();
    _initTimeZones();
  }

  Future<void> _initTimeZones() async {
    try {
      tz_data.initializeTimeZones();
    } catch (e) {
      debugPrint("TimeZones already initialized or error: $e");
    }
    setState(() {
      _allZones = tz.timeZoneDatabase.locations.keys.toList()..sort();
      // Ensure selected locations are valid
      if (_allZones.isNotEmpty) {
        if (!_allZones.contains(_sourceLocation))
          _sourceLocation = _allZones.first;
        if (!_allZones.contains(_destLocation)) _destLocation = _allZones.first;
      }
      _isInitialized = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentLocalTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  tz.TZDateTime _getConvertedTime() {
    final sourceLoc = tz.getLocation(_sourceLocation);
    final destLoc = tz.getLocation(_destLocation);

    final sourceTime = tz.TZDateTime(
      sourceLoc,
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return tz.TZDateTime.from(sourceTime, destLoc);
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _copyResult() {
    final result = _getConvertedTime();
    final text =
        '''
Timezone Conversion:
From: $_sourceLocation (${DateFormat('MM/dd/yyyy hh:mm a').format(DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute))})
To: $_destLocation (${DateFormat('MM/dd/yyyy hh:mm a').format(result)})
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Converted time copied!',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: AppColors.containerBackground,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'TIME ZONE CONVERTER',
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCurrentTimeCard(),
            const SizedBox(height: 16),
            _buildConverterSection(),
            const SizedBox(height: 16),
            _buildResultCard(),
            const SizedBox(height: 16),
            _buildWorldClockDashboard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTimeCard() {
    return _buildCard(
      child: Column(
        children: [
          const Text(
            "Local System Time",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('hh:mm:ss a').format(_currentLocalTime),
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 40,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          Text(
            DateFormat('EEEE, MMMM dd, yyyy').format(_currentLocalTime),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.containerBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentLocalTime.timeZoneName,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConverterSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.swap_horiz, color: AppColors.primaryBlue),
              SizedBox(width: 8),
              Text(
                "Time Zone Converter",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildZoneDropdown(
            "From",
            _sourceLocation,
            (val) => setState(() => _sourceLocation = val!),
          ),
          const SizedBox(height: 12),
          _buildZoneDropdown(
            "To",
            _destLocation,
            (val) => setState(() => _destLocation = val!),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSelectorBtn(
                  "Date",
                  DateFormat('MMM dd, yyyy').format(_selectedDate),
                  _selectDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSelectorBtn(
                  "Time",
                  _selectedTime.format(context),
                  _selectTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildZoneDropdown(
    String label,
    String value,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCards,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.elevatedCards,
          style: const TextStyle(color: AppColors.primaryText, fontSize: 16),
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.secondaryText),
          items: _allZones
              .map((z) => DropdownMenuItem(value: z, child: Text(z)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSelectorBtn(String label, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.containerBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final result = _getConvertedTime();
    return _buildCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Converted Time",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              IconButton(
                icon: const Icon(
                  Icons.copy,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
                onPressed: _copyResult,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('hh:mm a').format(result),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            DateFormat('EEEE, MMMM dd, yyyy').format(result),
            style: const TextStyle(color: AppColors.primaryBlue, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            _destLocation,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildWorldClockDashboard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Multi-Zone Comparison",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _popularZones.length,
            separatorBuilder: (context, index) =>
                const Divider(color: Colors.black12),
            itemBuilder: (context, index) {
              final zone = _popularZones[index];
              final loc = tz.getLocation(zone);
              final time = tz.TZDateTime.now(loc);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            zone.split('/').last.replaceAll('_', ' '),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            zone.split('/').first,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('hh:mm a').format(time),
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormat('MMM dd').format(time),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
