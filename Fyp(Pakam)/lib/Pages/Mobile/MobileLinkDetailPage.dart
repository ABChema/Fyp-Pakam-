// lib/pages/mobile/mobile_link_detail_page.dart

import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/ReuseableLineChart.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart';
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// Enum to manage the time range state, copied from web version
enum ReportTimeRange { sevenDays, oneMonth }

class Mobilelinkdetailpage extends StatefulWidget {
  const Mobilelinkdetailpage({super.key});

  @override
  State<Mobilelinkdetailpage> createState() => _MobilelinkdetailpageState();
}

class _MobilelinkdetailpageState extends State<Mobilelinkdetailpage> {
  // Key for the drawer, following mobile structure
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // State variables copied from web version
  bool _isLoading = true;
  String? _linkId;
  String? _linkUrl;
  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;

  // Data storage
  List<Map<String, dynamic>> _clickRecords = [];

  // Chart-specific state
  List<FlSpot> _chartSpots = [];
  List<String> _chartBottomLabels = [];
  double _maxYForChart = 10.0;

  @override
  void initState() {
    super.initState();
    // Logic to get arguments is UI-independent and copied directly
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('linkId')) {
      _linkId = args['linkId'];
      _linkUrl = args['linkUrl'];
      _fetchLinkDetails(); // Fetch data when the page loads
    } else {
      // Handle error case where no linkId is provided
      setState(() => _isLoading = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Get.back();
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Error: No link specified.")));
        }
      });
    }
  }

  /// Fetches data using POST. This logic is copied from the web version
  /// and the URI is updated for mobile development.
  Future<void> _fetchLinkDetails() async {
    if (_linkId == null) return;
    setState(() => _isLoading = true);

    // Clear old data
    _clickRecords = [];

    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final daysToSubtract =
      _selectedRange == ReportTimeRange.sevenDays ? 6 : 29;
      final startDate = DateTime.now().subtract(Duration(days: daysToSubtract));
      final formattedDate = DateFormat('d-M-yyyy').format(startDate);

      final body = jsonEncode({
        "date": formattedDate,
        "linkId": _linkId,
      });

      print("🚀 Fetching details for linkId: $_linkId from date: $formattedDate");

      final uri = Uri.parse('http://192.168.124.48:5000/getLinkClicks?userId=$userId');
      final res = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (mounted) {
        print("✅ API Response Status: ${res.statusCode}");
        print("📦 API Response Body: ${res.body}");

        if (res.statusCode == 200) {
          // IMPORTANT: Ensure the body is not empty before decoding
          if (res.body.isNotEmpty) {
            final data = jsonDecode(res.body) as List;
            setState(() {
              _clickRecords = List<Map<String, dynamic>>.from(data);
            });
            print("👍 Successfully parsed ${_clickRecords.length} records.");
            _processDataForChart();
          } else {
            print("⚠️ API returned 200 OK but the body was empty.");
            _processDataForChart(); // Process empty list to clear the chart
          }
        } else {
          _clickRecords = [];
          print("❌ Server Error: ${res.statusCode} - ${res.body}");
          _processDataForChart(); // Process empty list to clear the chart
        }
      }
    } catch (e) {
      if (mounted) {
        _clickRecords = [];
        print("🚨 Exception caught while fetching link details: $e");
        _processDataForChart(); // Process empty list to clear the chart
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Processes fetched data for the chart. Copied from the web version.
  /// Processes fetched data for the chart. COPIED and CORRECTED.
  void _processDataForChart() {
    // 1. Create a map to hold the aggregated counts for each day.
    final Map<String, Map<String, int>> dailyAggregates = {};

    // 2. Loop through the records returned from the API and aggregate them by day.
    for (final record in _clickRecords) {
      try {
        // The key is the date part of the timestamp, e.g., "2024-05-20"
        final dateKey = record['timestamp'] as String;

        // Initialize the map for this day if it doesn't exist yet
        if (!dailyAggregates.containsKey(dateKey)) {
          dailyAggregates[dateKey] = {'whatsapp': 0, 'telegram': 0};
        }

        // Add the clicks from the current record to the total for that day
        dailyAggregates[dateKey]!['whatsapp'] = (dailyAggregates[dateKey]!['whatsapp'] ?? 0) + (record['whatsapp'] as int? ?? 0);
        dailyAggregates[dateKey]!['telegram'] = (dailyAggregates[dateKey]!['telegram'] ?? 0) + (record['telegram'] as int? ?? 0);

      } catch(e) {
        print("Error processing a click record: $e. Record: $record");
        // Continue to the next record if one is malformed
      }
    }

    // 3. Now, build the chart spots using the aggregated data.
    final int numDays = _selectedRange == ReportTimeRange.sevenDays ? 7 : 30;
    final now = DateTime.now();
    final List<FlSpot> spots = [];
    final List<String> labels = [];
    double maxVal = 0;

    for (int i = 0; i < numDays; i++) {
      final date = now.subtract(Duration(days: numDays - 1 - i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date); // The key to look up in our aggregate map

      final label = _selectedRange == ReportTimeRange.sevenDays
          ? DateFormat('E').format(date) // 'Mon', 'Tue'
          : DateFormat('d').format(date);  // '20', '21'

      final clicksForDay = dailyAggregates[dateKey];
      final double totalClicks = (clicksForDay != null)
          ? (clicksForDay['whatsapp']! + clicksForDay['telegram']!).toDouble()
          : 0.0;

      spots.add(FlSpot(i.toDouble(), totalClicks));
      labels.add(label);

      if (totalClicks > maxVal) {
        maxVal = totalClicks;
      }
    }

    setState(() {
      _chartSpots = spots;
      _chartBottomLabels = labels;
      _maxYForChart = maxVal == 0 ? 10 : (maxVal * 1.2).ceilToDouble();
      print("Chart processing complete. Spots count: ${_chartSpots.length}. Max Y: $_maxYForChart");
    });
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
              // Main content area for this specific page
              _isLoading
                  ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 100),
                    child: CircularProgressIndicator(),
                  ))
                  : _buildMainContent(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the main content area with header, controls, graph, and list
  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildControls(),
          const SizedBox(height: 30),
          _buildGraphSection(),
          const SizedBox(height: 30),
          _buildClickDataList(),
        ],
      ),
    );
  }

  /// Header with back button and link URL, adapted for mobile
  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
          tooltip: 'Back to Analytics',
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Link Click Details",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              SelectableText(
                _linkUrl ?? 'No URL found',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Toggle buttons for time range selection, centered for mobile
  Widget _buildControls() {
    return Center(
      child: ToggleButtons(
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
              _fetchLinkDetails();
            });
          }
        },
        borderRadius: BorderRadius.circular(8),
        selectedBorderColor: Colors.blue,
        selectedColor: Colors.white,
        fillColor: Colors.blue,
        color: Colors.blue,
        constraints: const BoxConstraints(minHeight: 40.0, minWidth: 120),
        children: const [
          Text('Last 7 Days'),
          Text('Last 1 Month'),
        ],
      ),
    );
  }

  /// Renders the ReusableLineChart component
  Widget _buildGraphSection() {
    bool hasData = _chartSpots.any((spot) => spot.y > 0);
    if (!hasData) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.shade100,
        ),
        child: Center(
          child: Text(
            'No click data to graph for this period.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ),
      );
    }
    return ReusableLineChart(
      title: 'Total Clicks per Day',
      spots: _chartSpots,
      bottomTitles: _chartBottomLabels,
      maxYValue: _maxYForChart,
      maxXValue: (_selectedRange == ReportTimeRange.sevenDays ? 6 : 29).toDouble(),
      bottomTitleInterval: _selectedRange == ReportTimeRange.oneMonth ? 4.0 : 1.0,
      lineColor: Colors.green,
      belowBarColor: Colors.green,
    );
  }

  /// ADAPTED FOR MOBILE: Renders a ListView of Cards instead of a table.
  Widget _buildClickDataList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Daily Breakdown",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (_clickRecords.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20.0),
            child: Center(
                child:
                Text("No records found in the selected period.")),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _clickRecords.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              // Show most recent dates first
              final item = _clickRecords[_clickRecords.length - 1 - index];
              return _buildClickRecordCard(item);
            },
          ),
      ],
    );
  }

  /// NEW WIDGET: Builds a single Card for a daily click record.
  Widget _buildClickRecordCard(Map<String, dynamic> item) {
    final dateString = item['timestamp'];
    final formattedDate =
    DateFormat.yMMMMd('en_US').format(DateTime.parse(dateString));
    final whatsappClicks = item['whatsapp'] ?? 0;
    final telegramClicks = item['telegram'] ?? 0;
    final totalClicks = whatsappClicks + telegramClicks;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Total", totalClicks.toString()),
                _buildStatItem("WhatsApp", whatsappClicks.toString(),
                    color: Colors.green),
                _buildStatItem("Telegram", telegramClicks.toString(),
                    color: Colors.blue),
              ],
            )
          ],
        ),
      ),
    );
  }

  /// Helper for the card to show a single stat.
  Widget _buildStatItem(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color ?? Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}