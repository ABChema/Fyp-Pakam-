
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class ReusableLineChart extends StatelessWidget {
  final String title;
  final List<FlSpot> spots;
  final List<String> bottomTitles;
  final double maxYValue;
  final double maxXValue;
  final Color lineColor;
  final Color belowBarColor;
  final double bottomTitleInterval;
  const ReusableLineChart({
    super.key,
    required this.title,
    required this.spots,
    required this.bottomTitles,
    this.bottomTitleInterval = 4.0,
    this.maxYValue=40.0,
    this.maxXValue=7.0,
    this.lineColor = Colors.blue, // A sensible default color
    this.belowBarColor = Colors.blue, // A sensible default color
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The title is now a parameter
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 50),
        Container(
          height: MediaQuery.of(context).size.height*0.47,
         // width: MediaQuery.of(context).size.width*,
          child: LineChart(
            LineChartData(

              minX: 0,
              maxX: maxXValue, // Kept from your fix for padding
              minY: 0,
              // Parameters are used here
              maxY: 100,//maxYValue,

              borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey)),
              gridData: FlGridData(
                show: true,
                getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.5), strokeWidth: 2),
                getDrawingVerticalLine: (value) => FlLine(color: Colors.grey.withOpacity(0), strokeWidth: 0),
              ),
              titlesData: FlTitlesData(
                show: true,
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,reservedSize: 20,
                getTitlesWidget: (value, meta) {
                  return Text("");
                },
                ),

                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 20,//max(1, (maxYValue / 5).floorToDouble()), // Use parameter
                    reservedSize: 40,

                    getTitlesWidget: (value, meta) => Text(value.toInt().toString()),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: bottomTitleInterval,
                    getTitlesWidget: (value, meta) {
                      int index = value.toInt();
                      // Use parameter 'bottomTitles'
                      if (index >= 0 && index < bottomTitles.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0, left: 8, right: 8),
                          child: Text(
                            bottomTitles[index],
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(

                  // Use parameters for data and styling
                 preventCurveOverShooting: true,
                  spots: spots,
                  isCurved: true,
                  color: lineColor, // Use parameter
                  barWidth: 3,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: belowBarColor.withOpacity(0.3), // Use parameter
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}