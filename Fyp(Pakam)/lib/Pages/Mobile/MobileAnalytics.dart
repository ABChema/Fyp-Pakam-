// lib/pages/mobile/mobile_analytics.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebClickAnalytics.dart'; // Ensure this page is mobile-friendly
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/ReuseableLineChart.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart';
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'MobileClickAnalyticPage.dart';

class MobileAnalytics extends StatefulWidget {
  const MobileAnalytics({super.key});

  @override
  State<MobileAnalytics> createState() => _MobileAnalyticsState();
}

// Helper function and enums remain unchanged.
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

class _MobileAnalyticsState extends State<MobileAnalytics> {
  // Key for the drawer, following your Mobilehome structure
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // State variables for data and UI control
  bool _isLoading = true;
  List<FlSpot> _chartSpots = [];
  List<String> _bottomTitles = [];
  double _maxYValue = 10.0;
  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;
  AnalyticsFeature _selectedFeature = AnalyticsFeature.linkConverter;

  @override
  void initState() {
    super.initState();
    fetchAndProcessChartData();
  }

  // --- DATA FETCHING & PROCESSING LOGIC (Identical) ---
  // No changes needed in the logic itself. It correctly prepares the data.
  // ... (Your _getFeatureDisplayName, _getFeatureJsonKey, and fetchAndProcessChartData methods are perfect and can be pasted here without any changes)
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
      case AnalyticsFeature.clickAnalytics:
        return 'Click Analytics';
      default:
        return '';
    }
  }

  String _getFeatureJsonKey(AnalyticsFeature feature) {
    return feature.name;
  }

  void fetchAndProcessChartData() async {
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
        time: timeParam);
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
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(left: 8, right: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Mobileappbarwidget(),
              const SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              const SizedBox(height: 20),
              // This content part now includes the controls and the chart
              _buildAnalyticsContent(),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to build the main analytics content area
  Widget _buildAnalyticsContent() {
    final String featureName = _getFeatureDisplayName(_selectedFeature);
    final String timeName = _selectedRange == ReportTimeRange.sevenDays
        ? "Last 7 Days"
        : "Last 30 Days";
    final String chartTitle =
        "$timeName Usage Report"; // Simpler title for mobile
    final bool hasData = _chartSpots.any((spot) => spot.y > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildControls(), // Dropdown and toggle buttons
        const SizedBox(height: 24),
        _isLoading
            ? const Center(
                child: Padding(
                padding: EdgeInsets.symmetric(vertical: 80.0),
                child: CircularProgressIndicator(),
              ))
            : !hasData
                ? Center(
                    child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 80.0),
                    child: Text("No data for '$featureName' in this period."),
                  ))
                : ReusableLineChart(
                    // <<< USING THE NEW BAR CHART
                    title: chartTitle,
                    spots: _chartSpots,
                    bottomTitles: _bottomTitles,
                    maxYValue: _maxYValue,
                    maxXValue:
                        (_selectedRange == ReportTimeRange.sevenDays ? 6 : 29)
                            .toDouble(),
                    bottomTitleInterval:
                        _selectedRange == ReportTimeRange.oneMonth ? 4.0 : 1.0,
                    lineColor: Colors.green,
                    belowBarColor: Colors.green,
                  ),
      ],
    );
  }

  /// Controls widget, adapted for mobile with a Wrap
  Widget _buildControls() {
    return Center(
      child: Wrap(
        spacing: 16.0,
        runSpacing: 12.0,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade400),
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
                onChanged: (AnalyticsFeature? newValue) {
                  if (newValue == null) return;
                  if (newValue == AnalyticsFeature.clickAnalytics) {
                    Get.to(() => const ());
                  } else if (newValue != _selectedFeature) {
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
            fillColor: Colors.blue,
            color: Colors.blue,
            constraints: const BoxConstraints(minHeight: 40.0, minWidth: 100.0),
            children: const [Text('7 Days'), Text('1 Month')],
          )
        ],
      ),
    );
  }
}
