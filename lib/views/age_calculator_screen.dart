import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:weather/utils/app_colors.dart';

class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime? _birthDate;
  TimeOfDay? _birthTime;
  DateTime? _compareDate1;
  DateTime? _compareDate2;

  Timer? _timer;
  DateTime _currentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _birthDate != null) {
        setState(() {
          _currentDate = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime get _effectiveBirthDate {
    if (_birthDate == null) return DateTime.now();
    if (_birthTime == null) return _birthDate!;
    return DateTime(
      _birthDate!.year,
      _birthDate!.month,
      _birthDate!.day,
      _birthTime!.hour,
      _birthTime!.minute,
    );
  }

  Map<String, int> _calculateExactDifference(DateTime start, DateTime end) {
    int years = end.year - start.year;
    int months = end.month - start.month;
    int days = end.day - start.day;
    int hours = end.hour - start.hour;
    int minutes = end.minute - start.minute;
    int seconds = end.second - start.second;

    if (seconds < 0) {
      seconds += 60;
      minutes--;
    }
    if (minutes < 0) {
      minutes += 60;
      hours--;
    }
    if (hours < 0) {
      hours += 24;
      days--;
    }
    if (days < 0) {
      days += DateTime(end.year, end.month, 0).day;
      months--;
    }
    if (months < 0) {
      months += 12;
      years--;
    }
    
    return {
      'years': years,
      'months': months,
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
    };
  }

  Map<String, int> get exactAge => _birthDate == null 
    ? {} 
    : _calculateExactDifference(_effectiveBirthDate, _currentDate);

  DateTime get _nextBirthday {
    if (_birthDate == null) return DateTime.now();
    DateTime next = DateTime(_currentDate.year, _birthDate!.month, _birthDate!.day);
    if (next.isBefore(_currentDate) || next.isAtSameMomentAs(_currentDate)) {
      next = DateTime(_currentDate.year + 1, _birthDate!.month, _birthDate!.day);
    }
    return next;
  }

  Map<String, int> get timeToNextBirthday => _birthDate == null
    ? {}
    : _calculateExactDifference(_currentDate, _nextBirthday);

  String _getZodiacSign(int day, int month) {
    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return 'Aries ♈';
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return 'Taurus ♉';
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return 'Gemini ♊';
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return 'Cancer ♋';
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'Leo ♌';
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return 'Virgo ♍';
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return 'Libra ♎';
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return 'Scorpio ♏';
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) return 'Sagittarius ♐';
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) return 'Capricorn ♑';
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return 'Aquarius ♒';
    return 'Pisces ♓';
  }

  String _getChineseZodiac(int year) {
    const signs = ['Monkey 🐒', 'Rooster 🐓', 'Dog 🐕', 'Pig 🐖', 'Rat 🐀', 'Ox 🐂', 'Tiger 🐅', 'Rabbit 🐇', 'Dragon 🐉', 'Snake 🐍', 'Horse 🐎', 'Goat 🐐'];
    return signs[year % 12];
  }

  void _selectBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _birthDate) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  void _selectBirthTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _birthTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _birthTime = picked;
      });
    }
  }

  void _copyToClipboard() {
    if (_birthDate == null) return;
    final age = exactAge;
    final text = '''
Age Calculator Report:
----------------------
Date of Birth: ${DateFormat('MM/dd/yyyy').format(_birthDate!)} ${_birthTime?.format(context) ?? ''}
Current Age: ${age['years']} Years, ${age['months']} Months, ${age['days']} Days
Total Days: ${_currentDate.difference(_effectiveBirthDate).inDays}
Total Hours: ${_currentDate.difference(_effectiveBirthDate).inHours}
Next Birthday: ${DateFormat('MM/dd/yyyy').format(_nextBirthday)}
Zodiac: ${_getZodiacSign(_birthDate!.day, _birthDate!.month)}
Chinese Zodiac: ${_getChineseZodiac(_birthDate!.year)}
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Report copied to clipboard!'), backgroundColor: AppColors.primaryBlue),
    );
  }

  Widget _buildCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding ?? const EdgeInsets.all(20),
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
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.containerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.appBarBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "AGE CALCULATOR",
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
        actions: [
          if (_birthDate != null)
            IconButton(
              icon: Icon(Icons.copy, color: AppColors.primaryBlue),
              onPressed: _copyToClipboard,
              tooltip: 'Copy Report',
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDatePickerSection(),
              if (_birthDate != null) ...[
                const SizedBox(height: 16),
                _buildMainAgeSummary(),
                _buildNextBirthday(),
                _buildDetailedBreakdown(),
                _buildZodiacInfo(),
                _buildLifeStats(),
                _buildPlanetaryAge(),
              ] else ...[
                const SizedBox(height: 100),
                const Center(
                  child: Text(
                    'Select your Date of Birth to see the magic ✨',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _selectBirthDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryBlue.withOpacity(0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Date of Birth", style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(
                        _birthDate == null ? "Select Date" : DateFormat('MMM dd, yyyy').format(_birthDate!),
                        style: TextStyle(color: _birthDate == null ? AppColors.primaryBlue : AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _selectBirthTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryBlue.withOpacity(0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Time (Optional)", style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(
                        _birthTime == null ? "Select Time" : _birthTime!.format(context),
                        style: TextStyle(color: _birthTime == null ? AppColors.primaryBlue : AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_birthDate != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceCards,
                foregroundColor: AppColors.danger,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.danger.withOpacity(0.5)),
                ),
              ),
              onPressed: () {
                setState(() {
                  _birthDate = null;
                  _birthTime = null;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Reset Calculator", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildMainAgeSummary() {
    final age = exactAge;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text("Current Age", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildAgeComponent(age['years'].toString(), "Years"),
              Container(width: 1, height: 40, color: Colors.white24),
              _buildAgeComponent(age['months'].toString(), "Months"),
              Container(width: 1, height: 40, color: Colors.white24),
              _buildAgeComponent(age['days'].toString(), "Days"),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeBox(age['hours']!, "Hours"),
                _buildTimeBox(age['minutes']!, "Minutes"),
                _buildTimeBox(age['seconds']!, "Seconds"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeComponent(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, height: 1.1)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildTimeBox(int value, String label) {
    return Column(
      children: [
        Text(value.toString().padLeft(2, '0'), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()])),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildNextBirthday() {
    final next = timeToNextBirthday;
    final totalDaysToNext = _nextBirthday.difference(_currentDate).inDays;
    final progress = 1.0 - (totalDaysToNext / 365.0);

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cake, color: Colors.orange, size: 24),
              const SizedBox(width: 12),
              Text("Next Birthday", style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.containerBackground,
                      color: Colors.white,
                      strokeWidth: 8,
                    ),
                    Center(child: Text("${(progress * 100).toInt()}%", style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('EEEE, MMMM dd, yyyy').format(_nextBirthday), style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Text(
                      "${next['months']} months, ${next['days']} days left",
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedBreakdown() {
    final diff = _currentDate.difference(_effectiveBirthDate);
    final totalYears = diff.inDays ~/ 365;
    final totalMonths = (totalYears * 12) + (_currentDate.month - _effectiveBirthDate.month);
    final totalWeeks = diff.inDays ~/ 7;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Detailed Breakdown", style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _buildBreakdownItem("Total Years", NumberFormat.decimalPattern().format(totalYears)),
              _buildBreakdownItem("Total Months", NumberFormat.decimalPattern().format(totalMonths)),
              _buildBreakdownItem("Total Weeks", NumberFormat.decimalPattern().format(totalWeeks)),
              _buildBreakdownItem("Total Days", NumberFormat.decimalPattern().format(diff.inDays)),
              _buildBreakdownItem("Total Hours", NumberFormat.decimalPattern().format(diff.inHours)),
              _buildBreakdownItem("Total Minutes", NumberFormat.decimalPattern().format(diff.inMinutes)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.containerBackground, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: AppColors.primaryBlue, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildZodiacInfo() {
    return _buildCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Zodiac Sign", style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Text(_getZodiacSign(_birthDate!.day, _birthDate!.month), style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Container(width: 1, height: 50, color: AppColors.textSecondary.withOpacity(0.2)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Chinese Zodiac", style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Text(_getChineseZodiac(_birthDate!.year), style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifeStats() {
    final minutes = _currentDate.difference(_effectiveBirthDate).inMinutes;
    final beats = minutes * 72; // avg 72 bpm
    final breaths = minutes * 16; // avg 16 breaths per min
    final days = _currentDate.difference(_effectiveBirthDate).inDays;
    
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Life Statistics (Approx)", style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildStatRow(Icons.favorite, "Heartbeats", NumberFormat.compact().format(beats), Colors.redAccent),
          const SizedBox(height: 16),
          _buildStatRow(Icons.air, "Breaths Taken", NumberFormat.compact().format(breaths), Colors.lightBlue),
          const SizedBox(height: 16),
          _buildStatRow(Icons.nightlight_round, "Hours Slept", NumberFormat.compact().format(days * 8), Colors.indigoAccent),
          const SizedBox(height: 16),
          _buildStatRow(Icons.wb_sunny, "Sunrises Seen", NumberFormat.compact().format(days), Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 16),
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPlanetaryAge() {
    final days = _currentDate.difference(_effectiveBirthDate).inDays;
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Planetary Age", style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPlanetCard("Mercury", (days / 88).toStringAsFixed(1)),
                _buildPlanetCard("Venus", (days / 225).toStringAsFixed(1)),
                _buildPlanetCard("Mars", (days / 687).toStringAsFixed(1)),
                _buildPlanetCard("Jupiter", (days / 4333).toStringAsFixed(1)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPlanetCard(String name, String age) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.containerBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textSecondary.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(name, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text("$age yrs", style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
