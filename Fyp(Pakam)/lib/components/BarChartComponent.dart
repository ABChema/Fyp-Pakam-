import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../Services/DartService/dartServerCotrollers.dart';

class Barchartcomponent extends StatefulWidget {
  final barSize;
  final transform;
   Barchartcomponent({super.key, this.barSize,this.transform});

  @override
  State<Barchartcomponent> createState() => _BarchartcomponentState();
}

class _BarchartcomponentState extends State<Barchartcomponent> {
  Map<String, num>? statsData;

  final List<String> _chartKeys = const [
    'textBriefer',
    'textReplacer',
    'linkChecker',
    'shareLink',
    'linkConverter',
    'embedCode',
  ];

  final List<Color> _barColors = [
    Colors.amber,
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orangeAccent,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final apiResult = await Dartservercotrollers().getCountsStats(
        FirebaseAuth.instance.currentUser!.uid,
        time: '7d',
      );

      final Map<String, num> finalChartData = {};

      for (String key in _chartKeys) {
        if (apiResult != null &&
            apiResult.containsKey(key) &&
            apiResult[key] is num) {
          finalChartData[key] = apiResult[key]!;
        } else {
          finalChartData[key] = 0;
        }
      }

      if (mounted) {
        setState(() {
          statsData = finalChartData;
        });
      }
    } catch (e) {
      if (mounted) {
        final emptyData = {for (var key in _chartKeys) key: 0};
        setState(() {
          statsData = emptyData;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (statsData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (statsData!.isEmpty) {
      return const Center(child: Text('No stats available for this period'));
    }

    return SizedBox(
      height: 400,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          maxY: 100,//_getMaxY(),
          alignment: BarChartAlignment.spaceAround,
          barGroups: _createBarGroups(),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: _getBottomTitles,
                reservedSize: 42,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                interval: 10,//_calculateInterval(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _createBarGroups() {
    if (statsData == null) return [];

    List<BarChartGroupData> barGroups = [];
    int index = 0;
    statsData!.forEach((key, value) {
      final double barHeight = value == 0 ? 0.1 : value.toDouble();
      barGroups.add(BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: barHeight,
            color: _barColors[index % _barColors.length],
            width: widget.barSize??80,
            borderRadius: BorderRadius.circular(4),
          )
        ],
      ));
      index++;
    });
    return barGroups;
  }

  Widget _getBottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(
      color: Colors.grey,
      fontWeight: FontWeight.bold,
      fontSize: 10,
    );
    if (statsData == null) return Container();

    final keys = statsData!.keys.toList();
    final String text = (value.toInt() >= 0 && value.toInt() < keys.length)
        ? keys[value.toInt()]
        : '';

    // Create the base text widget
    Widget textWidget = Text(text, style: style);

    // Conditionally wrap it with Transform.rotate
    if (widget.transform == true) {
      return Transform.rotate(
        // Rotate 45 degrees clockwise. Use a negative angle.
        angle: math.pi / 4.5,
        // Align the text to start from the corner after rotation
        alignment: Alignment.topRight,
        child: Transform.translate(
            offset: Offset(30, 20),
            child: textWidget),
      );
    }

    // If not transforming, return the original widget
    return textWidget;
  }


  double _getMaxY() {
    if (statsData == null || statsData!.isEmpty) return 1;

    final maxY = statsData!.values.reduce((a, b) => a > b ? a : b);
    if (maxY < 1) return 1;

    return (maxY * 1.2);
  }

  double _calculateInterval() {
    final maxY = _getMaxY();
    if (maxY <= 1) return 0.2;
    if (maxY <= 10) return 2;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    return (maxY / 5).ceilToDouble();
  }
}