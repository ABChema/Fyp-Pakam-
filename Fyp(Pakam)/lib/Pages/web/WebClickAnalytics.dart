// lib/pages/Desktop/Webclickanalyticpage.dart

import 'dart:convert';
import 'dart:math'; // NEW: For calculating max Y value

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart'; // NEW: Import for FlSpot
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebLinkDetailPage.dart';

import 'package:fyppakam/components/WebSideBar.dart';
// NEW: Make sure the path to your ReusableLineChart is correct
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../components/DesktopAppbarWidget.dart';
import '../../components/ReuseableLineChart.dart';


class Webclickanalyticpage extends StatefulWidget {
  const Webclickanalyticpage({super.key});

  @override
  State<Webclickanalyticpage> createState() => _WebclickanalyticpageState();
}
enum ClickFilterType { all, whatsapp, telegram }
enum ReportTimeRange { sevenDays, oneMonth }

class _WebclickanalyticpageState extends State<Webclickanalyticpage> {
  bool _isLoading = true;

// Data lists
  List<dynamic> _allClickData = [];
  List<dynamic> _filteredClickData = [];

// Filter state
  ClickFilterType _selectedFilter = ClickFilterType.all;
  ReportTimeRange _selectedRange = ReportTimeRange.sevenDays;

// NEW: State variables for the chart data
  List<FlSpot> _chartSpots = [];
  List<String> _chartBottomLabels = [];
  double _maxYForChart = 50.0; // Default max Y value

  @override
  void initState() {
    super.initState();
    _fetchDataForSelectedRange();
  }

  Future<void> _fetchDataForSelectedRange() async {
    setState(() {
      _isLoading = true;
// Clear old chart data on new fetch
      _chartSpots = [];
      _chartBottomLabels = [];
    });

    final daysToSubtract = _selectedRange == ReportTimeRange.sevenDays ? 6 : 29;
    final startDate = DateTime.now().subtract(Duration(days: daysToSubtract));
    final formattedDate = DateFormat('d-M-yyyy').format(startDate); // Corrected format as per your requirement

    try {
      final res = await http.post(
          Uri.parse(
              "http://127.0.0.1:5000/getLinks?userId=${FirebaseAuth.instance.currentUser!.uid}"),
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
          // After fetching new data, apply the current filter which will also prepare the chart.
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

  /// MODIFIED: This function now also triggers chart data preparation.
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
      case ClickFilterType.all:
      default:
        newlyFilteredData = List.from(_allClickData); // Show all data.
        break;
    }


// Set state for the filtered list and then prepare chart data from it.
    setState(() {
      _filteredClickData = newlyFilteredData;
      _prepareChartData(); // NEW: Prepare chart data based on the latest filter
    });

  }


  void _prepareChartData() {
    final int numDays = _selectedRange == ReportTimeRange.sevenDays ? 7 : 30;
    final Map<String, double> dailyAggregates = {};

    for (var item in _filteredClickData) {
      // Convert Unix timestamp (milliseconds) to DateTime
      final date = DateTime.fromMillisecondsSinceEpoch(item['timestamp']);
      final dateKey = DateFormat('yyyy-MM-dd').format(date);

      double clickValue = 0;
      // Determine which count to use based on the filter
      switch (_selectedFilter) {
        case ClickFilterType.whatsapp:
          clickValue = (item['WhatsappCount'] ?? 0).toDouble();
          break;
        case ClickFilterType.telegram:
          clickValue = (item['TelegramCount'] ?? 0).toDouble();
          break;
        case ClickFilterType.all:
        default:
          clickValue = ((item['WhatsappCount'] ?? 0) + (item['TelegramCount'] ?? 0)).toDouble();
          break;
      }

      // Add the click value to the correct day
      dailyAggregates[dateKey] = (dailyAggregates[dateKey] ?? 0) + clickValue;
    }

// 2. Create chart spots and labels for the selected date range
    final now = DateTime.now();
    final List<FlSpot> spots = [];
    final List<String> labels = [];
    double maxVal = 0;

    for (int i = 0; i < numDays; i++) {
      // Iterate backwards from today to get the right order for the chart
      final date = now.subtract(Duration(days: numDays - 1 - i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      final label = DateFormat('MMM d').format(date);

      final clickCount = dailyAggregates[dateKey] ?? 0.0;

      spots.add(FlSpot(i.toDouble(), clickCount));
      labels.add(label);

      if (clickCount > maxVal) {
        maxVal = clickCount;
      }
    }

// 3. Update the state variables for the chart
    _chartSpots = spots;
    _chartBottomLabels = labels;
// Set max Y, adding 20% padding. Use a default if max is 0.
    _maxYForChart = maxVal == 0 ? 50 : (maxVal * 1.2).ceilToDouble();

  }

// Helper function for dropdown (no changes needed)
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

  @override
  Widget build(BuildContext context) {
// Main build method remains structurally the same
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
// --- Sidebar ---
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


// --- Main Content Area ---
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(width: 1),
                      ),
                      child: Column(
                        children: [
                          _buildHeaderAndControls(),
                          const SizedBox(height: 20),
                          _isLoading
                              ? const Expanded(
                              child: Center(
                                  child: CircularProgressIndicator()))
                              : Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  // MODIFIED: This now builds the real graph
                                  _buildGraphSection(),
                                  const SizedBox(height: 40),
                                  _filteredClickData.isEmpty
                                      ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: Text(
                                          "No link data found for selected filters.",
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ))
                                      : _buildClickDataTable(),
                                ],
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildHeaderAndControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
// --- Back Button and Title ---
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Get.back(),
              tooltip: 'Back to Analytics',
            ),
            const SizedBox(width: 10),
            const Text(
              "Click Analytics Report",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 20),
// --- Controls Row (Dropdown and Toggle) ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
// Dropdown Menu
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ClickFilterType>(
                  value: _selectedFilter,
                  items: ClickFilterType.values.map((filter) {
                    return DropdownMenuItem<ClickFilterType>(
                      value: filter,
                      child: Text(_getFilterDisplayName(filter)),
                    );
                  }).toList(),
                  onChanged: (ClickFilterType? newValue) {
                    if (newValue != null && newValue != _selectedFilter) {
                      setState(() => _selectedFilter = newValue);
// Apply filter on client side (fast). This will also update the chart.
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
                _selectedRange == ReportTimeRange.oneMonth,
              ],
              onPressed: (index) {
                final newRange = index == 0
                    ? ReportTimeRange.sevenDays
                    : ReportTimeRange.oneMonth;
                if (newRange != _selectedRange) {
                  setState(() => _selectedRange = newRange);
                  // Fetch new data from server for the new time range.
                  _fetchDataForSelectedRange();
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
                    child: Text('7 Days')),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('1 Month')),
              ],
            )
          ],
        ),
      ],
    );


  }

  /// MODIFIED: This now builds the ReusableLineChart with dynamic data.
  Widget _buildGraphSection() {
// Show a message if there are no spots to plot
    if (_chartSpots.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.shade200,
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
      title: '${_getFilterDisplayName(_selectedFilter)} per Day',
      spots: _chartSpots,
      bottomTitles: _chartBottomLabels,
      maxYValue: _maxYForChart,
      // The x-axis should go from 0 to N-1 days
      maxXValue: (_selectedRange == ReportTimeRange.sevenDays ? 7 : 30) - 1.0,
      // Change interval for 1 month view to avoid clutter
      bottomTitleInterval: _selectedRange == ReportTimeRange.oneMonth ? 4.0 : 1.0,
      lineColor: _selectedFilter == ClickFilterType.whatsapp ? Colors.green : Colors.blue,
      belowBarColor: _selectedFilter == ClickFilterType.whatsapp ? Colors.green : Colors.blue,
    );


  }

// Your original table widgets remain unchanged as they were already well-structured.
  Widget _buildClickDataTable() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _filteredClickData.length,
            itemBuilder: (context, index) {
              final item = _filteredClickData[index];
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: Colors.grey.shade200))),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        "${item['url']}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                        flex: 2,
                        child: Center(child: Text(
                            ((item['WhatsappCount'] ?? 0) + (item['TelegramCount'] ?? 0)).toString()
                        ))),
                    const SizedBox(width: 5),
                    Expanded(
                        flex: 2,
                        child: Center(
                            child:
                            Text(item['Whatsapp'] == true ? "Yes" : "No"))),
                    const SizedBox(width: 5),
                    Expanded(
                        flex: 2,
                        child: Center(
                            child:
                            Text(item['Telegram'] == true ? "Yes" : "No"))),
                    const SizedBox(width: 5),
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: TextButton(
                          onPressed: () {
                            Get.to(
                                  () =>  const Weblinkdetailpage(),
                              arguments: {
                                'linkId': item['id'],
                                'linkUrl': item['url'],
                              },
                            );
                            print("Navigate to details for ${item['url']}");
                          },
                          child: const Text("Details"),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
                gradient:
                const LinearGradient(colors: [Colors.blue, Colors.green]),
                borderRadius: BorderRadius.circular(5)),
            child: const Center(
              child: Text("Url",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
                gradient:
                const LinearGradient(colors: [Colors.green, Colors.blue]),
                borderRadius: BorderRadius.circular(5)),
            child: const Center(
                child: Text("Total Clicks",
                    style: TextStyle(color: Colors.white))),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: Colors.green[200],
                borderRadius: BorderRadius.circular(5)),
            child: const Center(child: Text("WhatsApp")),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: Colors.blue[200],
                borderRadius: BorderRadius.circular(5)),
            child: const Center(child: Text("Telegram")),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          flex: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: Colors.deepOrange[200],
                borderRadius: BorderRadius.circular(5)),
            child: const Center(child: Text("Analysis")),
          ),
        ),
      ],
    );
  }
}
