import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/components/DekstopSidebar.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../components/DesktopAppbarWidget.dart';
import '../../components/ReuseableLineChart.dart';

class Desktoplinkdetailpage extends StatefulWidget {
  const Desktoplinkdetailpage({super.key});

  @override
  State<Desktoplinkdetailpage> createState() => _DesktoplinkdetailpageState();
}

// Enum to manage the time range state
enum ReportTimeRange { sevenDays, oneMonth }

class _DesktoplinkdetailpageState extends State<Desktoplinkdetailpage> {
  // State variables for this page
  bool _isLoading = true;
  String? _linkId;
  String? _linkUrl;
  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;

  // Data storage
  List<Map<String, dynamic>> _clickRecords = [];

  // Chart-specific state
  List<FlSpot> _chartSpots = [];
  List<String> _chartBottomLabels = [];
  double _maxYForChart = 50.0;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('linkId')) {
      _linkId = args['linkId'];
      _linkUrl = args['linkUrl'];
      _fetchLinkDetails(); // Fetch data when the page loads
    } else {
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

  /// MODIFIED: Fetches data using POST with the correct body and handles server-side date filtering.
  Future<void> _fetchLinkDetails() async {
    if (_linkId == null) return;
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;

      // 1. Calculate the start date based on the selected range
      final daysToSubtract =
          _selectedRange == ReportTimeRange.sevenDays ? 6 : 29;
      final startDate = DateTime.now().subtract(Duration(days: daysToSubtract));
      final formattedDate = DateFormat('d-M-yyyy').format(startDate);

      // 2. Prepare the request body
      final body = jsonEncode({
        "date": formattedDate,
        "linkId": _linkId,
      });

      // 3. Make the POST request
      final uri =
          Uri.parse('http://localhost:5000/getLinkClicks?userId=$userId');
      final res = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (mounted) {
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as List;
          setState(() {
            _clickRecords = List<Map<String, dynamic>>.from(data);
          });
          // After fetching, process the data for the chart
          _processDataForChart();
        } else {
          _clickRecords = [];
          print("Server Error: ${res.statusCode} - ${res.body}");
        }
      }
    } catch (e) {
      if (mounted) {
        _clickRecords = [];
        print("Error fetching link details: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Processes the fetched data to generate chart spots and labels
  void _processDataForChart() {
    final Map<String, Map<String, dynamic>> dailyDataMap = {
      for (var item in _clickRecords) item['timestamp']: item
    };

    final int numDays = _selectedRange == ReportTimeRange.sevenDays ? 7 : 30;
    final now = DateTime.now();
    final List<FlSpot> spots = [];
    final List<String> labels = [];
    double maxVal = 0;

    for (int i = 0; i < numDays; i++) {
      final date = now.subtract(Duration(days: numDays - 1 - i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      final label = DateFormat('MMM d').format(date);

      final clicksForDay = dailyDataMap[dateKey];
      final totalClicks =
          ((clicksForDay?['whatsapp'] ?? 0) + (clicksForDay?['telegram'] ?? 0))
              .toDouble();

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
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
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
                      child: SingleChildScrollView(child: Desktopsidebar()),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1),
                      ),
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          // --- FIX FOR OVERFLOW ---
                          // Wrap the content in a SingleChildScrollView
                          : SingleChildScrollView(
                              child: _buildMainContent(),
                            ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the main content area with header, controls, graph, and table
  Widget _buildMainContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 20),
        _buildControls(),
        const SizedBox(height: 30),
        _buildGraphSection(),
        const SizedBox(height: 30),
        _buildClickDataTable(),
      ],
    );
  }

  /// Header with back button and link URL
  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
          tooltip: 'Back to Analytics',
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Link Click Details",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              SelectableText(
                _linkUrl ?? 'No URL found',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Toggle buttons for time range selection
  Widget _buildControls() {
    return ToggleButtons(
      isSelected: [
        _selectedRange == ReportTimeRange.sevenDays,
        _selectedRange == ReportTimeRange.oneMonth,
      ],
      onPressed: (index) {
        final newRange =
            index == 0 ? ReportTimeRange.sevenDays : ReportTimeRange.oneMonth;
        if (newRange != _selectedRange) {
          setState(() {
            _selectedRange = newRange;
            // When the range changes, we need to fetch new data from the server
            _fetchLinkDetails();
          });
        }
      },
      borderRadius: BorderRadius.circular(8),
      selectedBorderColor: Colors.blue,
      selectedColor: Colors.white,
      fillColor: Colors.blueAccent,
      color: Colors.blueAccent,
      constraints: const BoxConstraints(minHeight: 40.0),
      children: const [
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Last 7 Days')),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Last 1 Month')),
      ],
    );
  }

  Widget _buildGraphSection() {
    // Check if there are any actual clicks to display
    bool hasData = _chartSpots.any((spot) => spot.y > 0);

    if (!hasData) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.shade100,
        ),
        child: const Center(
          child: Text(
            'No click data available for the graph in this period.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }
    return ReusableLineChart(
      title: 'Total Clicks per Day',
      spots: _chartSpots,
      bottomTitles: _chartBottomLabels,
      maxYValue: _maxYForChart,
      maxXValue: (_selectedRange == ReportTimeRange.sevenDays ? 7 : 30) - 1.0,
      bottomTitleInterval:
          _selectedRange == ReportTimeRange.oneMonth ? 4.0 : 1.0,
      lineColor: Colors.green,
      belowBarColor: Colors.green,
    );
  }

  Widget _buildClickDataTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Daily Breakdown",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              _buildTableHeader(),
              if (_clickRecords.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(
                      child: Text(
                          "No click records found for this link in the selected period.")),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _clickRecords.length,
                  itemBuilder: (context, index) {
                    final item =
                        _clickRecords[_clickRecords.length - 1 - index];
                    return _buildTableRow(item);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: const Row(
        children: [
          Expanded(
              flex: 2,
              child:
                  Text("Date", style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Center(
                  child: Text("Total",
                      style: TextStyle(fontWeight: FontWeight.bold)))),
          Expanded(
              flex: 1,
              child: Center(
                  child: Text("WhatsApp",
                      style: TextStyle(fontWeight: FontWeight.bold)))),
          Expanded(
              flex: 1,
              child: Center(
                  child: Text("Telegram",
                      style: TextStyle(fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> item) {
    final dateString = item['timestamp'];
    final formattedDate =
        DateFormat.yMMMMd().format(DateTime.parse(dateString));
    final whatsappClicks = item['whatsapp'] ?? 0;
    final telegramClicks = item['telegram'] ?? 0;
    final totalClicks = whatsappClicks + telegramClicks;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(formattedDate)),
          Expanded(flex: 1, child: Center(child: Text("$totalClicks"))),
          Expanded(
              flex: 1,
              child: Center(
                  child: Text("$whatsappClicks",
                      style: const TextStyle(color: Colors.green)))),
          Expanded(
              flex: 1,
              child: Center(
                  child: Text("$telegramClicks",
                      style: const TextStyle(color: Colors.blue)))),
        ],
      ),
    );
  }
}
