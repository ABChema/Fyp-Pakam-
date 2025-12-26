// lib/pages/mobile/Mobileclickanalyticpage.dart

import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/ReuseableLineChart.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart'; // Added for structure
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart'; // Added for structure
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'MobileLinkDetailPage.dart';

// You will need to create a mobile version for this page too.
// import 'package:fyppakam/Pages/mobile/MobileLinkDetailPage.dart';

// Enums are copied directly from the web version
enum ClickFilterType { all, whatsapp, telegram }
enum ReportTimeRange { sevenDays, oneMonth }

class Mobileclickanalyticpage extends StatefulWidget {
  const Mobileclickanalyticpage({super.key});

  @override
  State<Mobileclickanalyticpage> createState() =>
      _MobileclickanalyticpageState();
}

class _MobileclickanalyticpageState extends State<Mobileclickanalyticpage> {
  // Key for drawer, following your mobile structure
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // All state management logic is copied directly from the web version.
  bool _isLoading = true;
  List<dynamic> _allClickData = [];
  List<dynamic> _filteredClickData = [];
  ClickFilterType _selectedFilter = ClickFilterType.all;
  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;
  List<FlSpot> _chartSpots = [];
  List<String> _chartBottomLabels = [];
  double _maxYForChart = 50.0;

  @override
  void initState() {
    super.initState();
    _fetchDataForSelectedRange();
  }

  // --- DATA FETCHING AND LOGIC (Identical to Webclickanalyticpage) ---
  // These methods are UI-independent and work perfectly without changes.
  Future<void> _fetchDataForSelectedRange() async {
    setState(() {
      _isLoading = true;
      _chartSpots = [];
      _chartBottomLabels = [];
    });
    final daysToSubtract = _selectedRange == ReportTimeRange.sevenDays ? 6 : 29;
    final startDate = DateTime.now().subtract(Duration(days: daysToSubtract));
    final formattedDate = DateFormat('d-M-yyyy').format(startDate);
    try {
      final res = await http.post(
          Uri.parse(
              "http://192.168.124.48:5000/getLinks?userId=${FirebaseAuth.instance.currentUser!.uid}"),
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json"
          },
          body: jsonEncode({"date": formattedDate}));
      if (mounted) {
        if (res.statusCode == 200) {
          var data = jsonDecode(res.body);
          setState(() {
            _allClickData = data;
          });
          _applyClientSideFilter();
        } else {
          setState(() {
            _allClickData = [];
            _filteredClickData = [];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        print("Error fetching click analytics: $e");
        setState(() {
          _allClickData = [];
          _filteredClickData = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyClientSideFilter() {
    List<dynamic> newlyFilteredData;
    switch (_selectedFilter) {
      case ClickFilterType.whatsapp:
        newlyFilteredData =
            _allClickData.where((item) => item['Whatsapp'] == true).toList();
        break;
      case ClickFilterType.telegram:
        newlyFilteredData =
            _allClickData.where((item) => item['Telegram'] == true).toList();
        break;
      default:
        newlyFilteredData = List.from(_allClickData);
        break;
    }
    setState(() {
      _filteredClickData = newlyFilteredData;
      _prepareChartData();
    });
  }

  void _prepareChartData() {
    final int numDays = _selectedRange == ReportTimeRange.sevenDays ? 7 : 30;
    final Map<String, double> dailyAggregates = {};
    for (var item in _filteredClickData) {
      final date = DateTime.fromMillisecondsSinceEpoch(item['timestamp']);
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      double clickValue = 0;
      switch (_selectedFilter) {
        case ClickFilterType.whatsapp:
          clickValue = (item['WhatsappCount'] ?? 0).toDouble();
          break;
        case ClickFilterType.telegram:
          clickValue = (item['TelegramCount'] ?? 0).toDouble();
          break;
        default:
          clickValue = ((item['WhatsappCount'] ?? 0) +
              (item['TelegramCount'] ?? 0))
              .toDouble();
          break;
      }
      dailyAggregates[dateKey] = (dailyAggregates[dateKey] ?? 0) + clickValue;
    }
    final now = DateTime.now();
    final List<FlSpot> spots = [];
    final List<String> labels = [];
    double maxVal = 0;
    for (int i = 0; i < numDays; i++) {
      final date = now.subtract(Duration(days: numDays - 1 - i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      final label = _selectedRange == ReportTimeRange.sevenDays
          ? DateFormat('E').format(date)
          : DateFormat('d').format(date);
      final clickCount = dailyAggregates[dateKey] ?? 0.0;
      spots.add(FlSpot(i.toDouble(), clickCount));
      labels.add(label);
      if (clickCount > maxVal) {
        maxVal = clickCount;
      }
    }
    _chartSpots = spots;
    _chartBottomLabels = labels;
    _maxYForChart = maxVal == 0 ? 10 : (maxVal * 1.2).ceilToDouble();
  }

  String _getFilterDisplayName(ClickFilterType filter) {
    switch (filter) {
      case ClickFilterType.whatsapp:
        return 'WhatsApp Clicks';
      case ClickFilterType.telegram:
        return 'Telegram Clicks';
      default:
        return 'All Clicks';
    }
  }

  // --- BUILD METHOD: Following the new requested mobile structure ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          // Matching the margin from mobile_analytics.dart
          margin: const EdgeInsets.only(left: 8, right: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Standard app bar widgets from your structure
              Mobileappbarwidget(),
              const SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              const SizedBox(height: 20),

              // This page's specific content starts here
              _buildClickAnalyticsContent(),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to build the main content area for this page
  Widget _buildClickAnalyticsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildControls(), // The dropdown and toggle buttons
        const SizedBox(height: 24),
        _isLoading
            ? const Center(
            child: Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: CircularProgressIndicator()))
            : Column(
          children: [
            _buildGraphSection(),
            const SizedBox(height: 32),
            _buildClickDataList(), // The mobile-friendly list of cards
          ],
        ),
      ],
    );
  }

  // --- UI WIDGETS ADAPTED FOR MOBILE (UNCHANGED) ---

  Widget _buildControls() {
    return Wrap(
      spacing: 16.0,
      runSpacing: 12.0,
      alignment: WrapAlignment.center,
      children: [
        // Dropdown Menu for filtering
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ClickFilterType>(
              value: _selectedFilter,
              items: ClickFilterType.values.map((filter) {
                return DropdownMenuItem(
                    value: filter, child: Text(_getFilterDisplayName(filter)));
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null && newValue != _selectedFilter) {
                  setState(() => _selectedFilter = newValue);
                  _applyClientSideFilter();
                }
              },
            ),
          ),
        ),
        // Toggle Buttons for Time Range
        ToggleButtons(
          isSelected: [
            _selectedRange == ReportTimeRange.sevenDays,
            _selectedRange == ReportTimeRange.oneMonth
          ],
          onPressed: (index) {
            final newRange = index == 0
                ? ReportTimeRange.sevenDays
                : ReportTimeRange.oneMonth;
            if (newRange != _selectedRange) {
              setState(() => _selectedRange = newRange);
              _fetchDataForSelectedRange();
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
    );
  }

  Widget _buildGraphSection() {
    if (_chartSpots.isEmpty) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade100,
        ),
        child: Center(
            child: Text('No click data to display in this period.',
                style: TextStyle(color: Colors.grey.shade600))),
      );
    }
    return ReusableLineChart(
      title: '${_getFilterDisplayName(_selectedFilter)} per Day',
      spots: _chartSpots,
      bottomTitles: _chartBottomLabels,
      maxYValue: _maxYForChart,
      maxXValue:
      (_selectedRange == ReportTimeRange.sevenDays ? 6 : 29).toDouble(),
      bottomTitleInterval:
      _selectedRange == ReportTimeRange.oneMonth ? 4.0 : 1.0,
      lineColor:
      _selectedFilter == ClickFilterType.whatsapp ? Colors.green : Colors.blue,
      belowBarColor:
      _selectedFilter == ClickFilterType.whatsapp ? Colors.green : Colors.blue,
    );
  }

  /// A mobile-friendly list view instead of a wide table.
  Widget _buildClickDataList() {
    if (_filteredClickData.isEmpty) {
      return const Center(
          child: Text("No link data found for selected filters."));
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredClickData.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _filteredClickData[index];
        return _buildClickListItem(item); // Build a card for each item
      },
    );
  }

  /// A dedicated widget to display a single link's data in a card.
  Widget _buildClickListItem(Map<String, dynamic> item) {
    final int totalClicks =
        (item['WhatsappCount'] ?? 0) + (item['TelegramCount'] ?? 0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // URL as the title
            Text(
              item['url'] ?? 'No URL',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(height: 20),
            // Row for stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(
                    Icons.ads_click, "Total Clicks", totalClicks.toString()),
                _buildStatItem(Icons.message, "WhatsApp",
                    (item['Whatsapp'] == true ? "yes" : "No").toString(),
                    color: Colors.green),
                _buildStatItem(Icons.send, "Telegram",
                    (item['Telegram'] == true ? "Yes" : "No").toString(),
                    color: Colors.blue),
              ],
            ),
            const SizedBox(height: 10),
            // Details Button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                   Get.to(
                     () => const Mobilelinkdetailpage(),
                     arguments: {'linkId': item['id'], 'linkUrl': item['url']},
                  );
                  print("Navigate to details for ${item['url']}");
                },
                child: const Text("View Details"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to build a small stat display with an icon, label, and value.
  Widget _buildStatItem(IconData icon, String label, String value,
      {Color color = Colors.black87}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}