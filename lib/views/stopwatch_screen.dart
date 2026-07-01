import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:weather/utils/app_colors.dart';

class LapRecord {
  final int index;
  final Duration lapTime;
  final Duration totalTime;

  LapRecord({
    required this.index,
    required this.lapTime,
    required this.totalTime,
  });
}

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;

  final List<LapRecord> _laps = [];
  Duration _lastLapTime = Duration.zero;

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _toggleTimer() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer?.cancel();
    } else {
      _stopwatch.start();
      _timer = Timer.periodic(const Duration(milliseconds: 10), (Timer t) {
        if (mounted) setState(() {});
      });
    }
    setState(() {});
  }

  void _resetTimer() {
    _stopwatch.stop();
    _timer?.cancel();
    _stopwatch.reset();
    _laps.clear();
    _lastLapTime = Duration.zero;
    setState(() {});
  }

  void _recordLap() {
    final currentTotal = _stopwatch.elapsed;
    final lapTime = currentTotal - _lastLapTime;

    setState(() {
      _laps.insert(
        0,
        LapRecord(
          index: _laps.length + 1,
          lapTime: lapTime,
          totalTime: currentTotal,
        ),
      );
      _lastLapTime = currentTotal;
    });
  }

  String _formatDuration(Duration d, {bool includeHours = false}) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String threeDigits(int n) => n.toString().padLeft(3, "0");

    String hours = twoDigits(d.inHours);
    String minutes = twoDigits(d.inMinutes.remainder(60));
    String seconds = twoDigits(d.inSeconds.remainder(60));
    String ms = threeDigits(d.inMilliseconds.remainder(1000)).substring(0, 2);

    if (includeHours || d.inHours > 0) {
      return "$hours:$minutes:$seconds.$ms";
    }
    return "$minutes:$seconds.$ms";
  }

  Duration get _fastestLap {
    if (_laps.isEmpty) return Duration.zero;
    return _laps.map((e) => e.lapTime).reduce((a, b) => a < b ? a : b);
  }

  Duration get _slowestLap {
    if (_laps.isEmpty) return Duration.zero;
    return _laps.map((e) => e.lapTime).reduce((a, b) => a > b ? a : b);
  }

  Duration get _averageLap {
    if (_laps.isEmpty) return Duration.zero;
    final total = _laps
        .map((e) => e.lapTime.inMilliseconds)
        .reduce((a, b) => a + b);
    return Duration(milliseconds: total ~/ _laps.length);
  }

  void _copyResults() {
    if (_laps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No laps to copy!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final StringBuffer sb = StringBuffer();
    sb.writeln('Advanced Stopwatch Results:');
    sb.writeln(
      'Total Time: ${_formatDuration(_stopwatch.elapsed, includeHours: true)}',
    );
    sb.writeln('Fastest Lap: ${_formatDuration(_fastestLap)}');
    sb.writeln('Slowest Lap: ${_formatDuration(_slowestLap)}');
    sb.writeln('Average Lap: ${_formatDuration(_averageLap)}');
    sb.writeln('\nLaps:');
    for (var lap in _laps.reversed) {
      sb.writeln(
        'Lap ${lap.index} - ${_formatDuration(lap.lapTime)} (Total: ${_formatDuration(lap.totalTime)})',
      );
    }

    Clipboard.setData(ClipboardData(text: sb.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Results copied to clipboard!'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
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
          "STOPWATCH",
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTimeDisplay(),
              const SizedBox(height: 16),
              _buildControls(),
              if (_laps.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildStatistics(),
                const SizedBox(height: 16),
                _buildLapList(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeDisplay() {
    final d = _stopwatch.elapsed;
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String threeDigits(int n) => n.toString().padLeft(3, "0");

    String hours = twoDigits(d.inHours);
    String minutes = twoDigits(d.inMinutes.remainder(60));
    String seconds = twoDigits(d.inSeconds.remainder(60));
    String ms = threeDigits(d.inMilliseconds.remainder(1000)).substring(0, 2);

    return _buildCard(
      child: Column(
        children: [
          Text(
            "Stopwatch",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (d.inHours > 0) ...[
                _buildTimeUnit(hours, "HH"),
                Text(
                  " : ",
                  style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.5),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              _buildTimeUnit(minutes, "MM"),
              Text(
                " : ",
                style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildTimeUnit(seconds, "SS"),
              Text(
                " . ",
                style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildTimeUnit(ms, "MS", color: AppColors.primaryBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(
    String value,
    String label, {
    Color? color,
  }) {
    final textColor = color ?? AppColors.textPrimary;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 48,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: textColor.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    final bool isRunning = _stopwatch.isRunning;
    final bool hasStarted = _stopwatch.elapsedMilliseconds > 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCircleBtn(
          icon: isRunning ? Icons.flag : Icons.refresh,
          color: isRunning ? AppColors.textPrimary : Colors.redAccent,
          onTap: isRunning ? _recordLap : (hasStarted ? _resetTimer : null),
        ),
        _buildPrimaryBtn(
          icon: isRunning ? Icons.pause : Icons.play_arrow,
          color: isRunning ? Colors.orangeAccent : AppColors.primaryBlue,
          onTap: _toggleTimer,
        ),
        _buildCircleBtn(
          icon: Icons.copy,
          color: AppColors.textSecondary,
          onTap: hasStarted ? _copyResults : null,
        ),
      ],
    );
  }

  Widget _buildCircleBtn({
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(32),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: onTap == null ? AppColors.containerBackground : AppColors.cardBackground,
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap == null ? Colors.transparent : color.withOpacity(0.3),
          ),
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.textSecondary.withOpacity(0.6) : color,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildPrimaryBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 40),
      ),
    );
  }

  Widget _buildStatistics() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Session Statistics",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                "Fastest",
                _formatDuration(_fastestLap),
                Colors.greenAccent,
              ),
              _buildStatItem(
                "Slowest",
                _formatDuration(_slowestLap),
                Colors.redAccent,
              ),
              _buildStatItem(
                "Average",
                _formatDuration(_averageLap),
                Colors.orangeAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildLapList() {
    final fastestLapTime = _fastestLap;
    final slowestLapTime = _slowestLap;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Laps (${_laps.length})",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Lap",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                "Lap Time",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                "Overall Time",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          Divider(color: AppColors.textSecondary.withOpacity(0.2), height: 24),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _laps.length,
            itemBuilder: (context, index) {
              final lap = _laps[index];
              final isFastest = lap.lapTime == fastestLapTime && _laps.length > 1;
              final isSlowest = lap.lapTime == slowestLapTime && _laps.length > 1;

              Color textColor = AppColors.textPrimary;
              if (isFastest) textColor = Colors.greenAccent;
              if (isSlowest) textColor = Colors.redAccent;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      lap.index.toString().padLeft(2, '0'),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _formatDuration(lap.lapTime),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _formatDuration(lap.totalTime, includeHours: true),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontFamily: 'monospace',
                      ),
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
