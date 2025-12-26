// lib/pages/web_analytics.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebClickAnalytics.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/WebSideBar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/ReuseableLineChart.dart';
import '../Desktop/DesktopClickAnalyticPage.dart'; // <<< CHANGE: Make sure this import is correct



class Webanalytics extends StatefulWidget {
  const Webanalytics({super.key});

  @override
  State<Webanalytics> createState() => _WebanalyticsState();
}
// Helper function remains unchanged.
DateTime? _parseDate(String? dateString) {
  if (dateString == null) return null;
  try {
    final parts = dateString.split('/');
    if (parts.length != 3) return null;
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]) + 2000;
    return DateTime(year, month, day);
  } catch (e) {
    return null;
  }
}

// Enum for the time range
enum ReportTimeRange { sevenDays, oneMonth }


enum AnalyticsFeature {
  linkConverter,
  textBriefer,
  textReplacer,
  linkChecker,
  shareLink,
  embedCode,
  clickAnalytics,
}
class _WebanalyticsState extends State<Webanalytics> {


  bool _isLoading = true;
  List<FlSpot> _chartSpots = [];
  List<String> _bottomTitles = [];
  double _maxYValue = 25.0;

  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;
  AnalyticsFeature _selectedFeature = AnalyticsFeature.linkConverter;

  @override
  void initState() {
    super.initState();
    fetchAndProcessChartData();

  }

  // Helper to get a user-friendly display name for the feature
  String _getFeatureDisplayName(AnalyticsFeature feature) {
    switch (feature) {
      case AnalyticsFeature.linkConverter:
        return 'Link Converter';
      case AnalyticsFeature.textBriefer:
        return 'Text Briefer';
      case AnalyticsFeature.textReplacer:
        return 'Text Replacer';
      case AnalyticsFeature.linkChecker:
        return 'Link Checker';
      case AnalyticsFeature.shareLink:
        return 'Share Link';
      case AnalyticsFeature.embedCode:
        return 'Embed Code';
      case AnalyticsFeature.clickAnalytics: // <<< NEW
        return 'Click Analytics';
      default:
        return '';
    }
  }

  // Helper to get the JSON key for the selected feature
  String _getFeatureJsonKey(AnalyticsFeature feature) {
    return feature.name;
  }

  void fetchAndProcessChartData() async {
    // This method remains the same, no changes needed here.
    setState(() {
      _isLoading = true;
    });

    final String timeParam;
    final int numberOfDays;
    final String titleDateFormat;
    switch (_selectedRange) {
      case ReportTimeRange.oneMonth:
        timeParam = "1m report";
        numberOfDays = 30;
        titleDateFormat = 'd/M';
        break;
      case ReportTimeRange.sevenDays:
      default:
        timeParam = "7d report";
        numberOfDays = 7;
        titleDateFormat = 'E';
    }

    final String featureKey = _getFeatureJsonKey(_selectedFeature);

    final response = await Dartservercotrollers().getCountsStats(
      FirebaseAuth.instance.currentUser!.uid,
      time: timeParam,
    );

    if (mounted && response != null && response['status'] == 'success') {
      final List<dynamic> dailyRecords = response['data'];

      final now = DateTime.now();
      List<FlSpot> spots =
      List.generate(numberOfDays, (index) => FlSpot(index.toDouble(), 0));
      List<String> titles = List.generate(numberOfDays, (index) {
        final day = now.subtract(Duration(days: (numberOfDays - 1) - index));
        return DateFormat(titleDateFormat).format(day);
      });
      double maxCount = 0;

      if (dailyRecords.isNotEmpty) {
        for (final record in dailyRecords) {
          final DateTime? date = _parseDate(record['date']);
          if (date == null) continue;

          final int count = record[featureKey] ?? 0;
          final int daysAgo = now.difference(date).inDays;

          if (daysAgo >= 0 && daysAgo < numberOfDays) {
            int index = (numberOfDays - 1) - daysAgo;
            spots[index] = FlSpot(index.toDouble(), count.toDouble());
            if (count > maxCount) {
              maxCount = count.toDouble();
            }
          }
        }
      }
      setState(() {
        _chartSpots = spots;
        _bottomTitles = titles;
        _maxYValue = maxCount > 0 ? maxCount * 1.2 : 10.0;
        _isLoading = false;
      });
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String featureName = _getFeatureDisplayName(_selectedFeature);
    final String timeName = _selectedRange == ReportTimeRange.sevenDays
        ? "Last 7 Days"
        : "Last 30 Days";
    final String chartTitle = "$timeName Usage Report ($featureName)";
    final bool hasData = _chartSpots.any((spot) => spot.y > 0);

    return Scaffold(
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DesktopandWebappbarwidget(),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      padding:
                      const EdgeInsets.only(left: 5, right: 5, top: 10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1),
                      ),
                      child: SingleChildScrollView(child: Websidebar()),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      margin: const EdgeInsets.only(bottom: 5),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DesktopandWebappbarintrowidget(),
                            const SizedBox(height: 20),
                            _buildControlsRow(),
                            const SizedBox(height: 20),
                            _isLoading
                                ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(50.0),
                                  child: CircularProgressIndicator(),
                                ))
                                : !hasData
                                ? Center(
                                child: Text(
                                    "No data available for '$featureName' in the selected period."))
                                : ReusableLineChart(
                              title: chartTitle,
                              spots: _chartSpots,
                              bottomTitles: _bottomTitles,
                              maxYValue: _maxYValue,
                              maxXValue: (_selectedRange ==
                                  ReportTimeRange.sevenDays
                                  ? 7 - 1
                                  : 30 - 1)
                                  .toDouble(),
                              bottomTitleInterval: _selectedRange ==
                                  ReportTimeRange.oneMonth
                                  ? 4.0
                                  : 1.0,
                              lineColor: Colors.green,
                              belowBarColor: Colors.green,
                            ),
                            // --- REMOVED: The entire table widget ---
                          ],
                        ),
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
  }

  Widget _buildControlsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<AnalyticsFeature>(
              value: _selectedFeature,
              items: AnalyticsFeature.values.map((feature) {
                return DropdownMenuItem<AnalyticsFeature>(
                  value: feature,
                  child: Text(_getFeatureDisplayName(feature)),
                );
              }).toList(),
              // <<< MODIFIED: onChanged logic
              onChanged: (AnalyticsFeature? newValue) {
                if (newValue == null) return;

                if (newValue == AnalyticsFeature.clickAnalytics) {
                  // Navigate to the click analytics page
                  Get.to(() => Webclickanalyticpage());
                } else if (newValue != _selectedFeature) {
                  // Handle other feature changes
                  setState(() {
                    _selectedFeature = newValue;
                    fetchAndProcessChartData();
                  });
                }
              },
            ),
          ),
        ),
        ToggleButtons(
          isSelected: [
            _selectedRange == ReportTimeRange.sevenDays,
            _selectedRange == ReportTimeRange.oneMonth,
          ],
          onPressed: (index) {
            final newRange = index == 0
                ? ReportTimeRange.sevenDays
                : ReportTimeRange.oneMonth;
            if (newRange != _selectedRange) {
              setState(() {
                _selectedRange = newRange;
                fetchAndProcessChartData();
              });
            }
          },
          borderRadius: BorderRadius.circular(8),
          selectedBorderColor: Colors.blue,
          selectedColor: Colors.white,
          fillColor: Colors.blueAccent,
          color: Colors.blueAccent,
          constraints: const BoxConstraints(minHeight: 40.0, minWidth: 100.0),
          children: const [
            Text('7 Days'),
            Text('1 Month'),
          ],
        )
      ],
    );
  }
}