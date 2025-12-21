import 'package:csc234_proj_g1/components/background_scaffold.dart';
import 'package:csc234_proj_g1/components/custom_appbar.dart';
import 'package:csc234_proj_g1/components/custom_bottom_navbar.dart';
import 'package:csc234_proj_g1/models/device.dart';
import 'package:csc234_proj_g1/pages/add_device.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  int _currentIndex = 0;
  List<Device> _devices = [];
  bool _isLoading = true;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;

  final List<Map<String, dynamic>> monthlyData = [
    {'month': 'JAN', 'price': null, 'controller': TextEditingController()},
    {'month': 'FEB', 'price': null, 'controller': TextEditingController()},
    {'month': 'MAR', 'price': null, 'controller': TextEditingController()},
    {'month': 'APR', 'price': null, 'controller': TextEditingController()},
    {'month': 'MAY', 'price': null, 'controller': TextEditingController()},
    {'month': 'JUN', 'price': null, 'controller': TextEditingController()},
    {'month': 'JUL', 'price': null, 'controller': TextEditingController()},
    {'month': 'AUG', 'price': null, 'controller': TextEditingController()},
    {'month': 'SEP', 'price': null, 'controller': TextEditingController()},
    {'month': 'OCT', 'price': null, 'controller': TextEditingController()},
    {'month': 'NOV', 'price': null, 'controller': TextEditingController()},
    {'month': 'DEC', 'price': null, 'controller': TextEditingController()},
  ];

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _loadData();
  }

  // Method to save data to Firestore
  Future<void> _saveData() async {
  if (_user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('You must be logged in to save data')),
    );
    return;
  }

  try {
    setState(() => _isLoading = true);
    
    // Prepare data to save
    final dataToSave = {
      'year': 2025,
      'updatedAt': FieldValue.serverTimestamp(),
      'months': {
        for (var data in monthlyData)
          data['month']: double.tryParse(data['controller'].text) ?? 0.0
      }
    };

    // Save to Firestore under user's document
    await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('electricityRecords')
        .doc('2025')
        .set(dataToSave, SetOptions(merge: true));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data saved successfully!')),
    );
  } catch (e) {
    debugPrint('Error saving data: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to save data: ${e.toString()}')),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}

  // Method to load data from Firestore
  Future<void> _loadData() async {
  if (_user == null) return;

  setState(() => _isLoading = true);

  try {
    final doc = await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('electricityRecords')
        .doc('2025')
        .get();

    if (doc.exists) {
      final data = doc.data();
      if (data != null && data['months'] != null) {
        final monthsData = data['months'] as Map<String, dynamic>;
        for (var monthData in monthlyData) {
          final month = monthData['month'] as String;
          if (monthsData.containsKey(month)) {
            final price = monthsData[month] as double?;
            monthData['controller'].text = price?.toStringAsFixed(2) ?? '';
          }
        }
      }
    }
  } catch (e) {
    debugPrint('Error loading data: $e');
  } finally {
    setState(() => _isLoading = false);
  }
}

  double get maxY {
    double max = 1000; // Default minimum max value
    for (var data in monthlyData) {
      final price = double.tryParse((data['controller'] as TextEditingController).text) ?? 0.0;
      if (price > max) {
        max = price;
      }
    }
    return max * 1.2; // Add 20% padding above the highest value
  }

  double get total {
    double sum = 0.0;
    for (var data in monthlyData) {
      sum += double.tryParse((data['controller'] as TextEditingController).text) ?? 0.0;
    }
    return sum;
  }

  List<FlSpot> get spots {
    return monthlyData.asMap().entries.map((entry) {
      final price = double.tryParse((entry.value['controller'] as TextEditingController).text) ?? 0.0;
      return FlSpot(entry.key.toDouble(), price);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const BackgroundScaffold(
        appBar: CustomAppBar(),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return BackgroundScaffold(
      appBar: CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Electricity Record',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              const Text(
                'Year: 2025',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: monthlyData.length.toDouble() - 1,
                    minY: 0,
                    maxY: maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: const Color.fromARGB(255, 255, 124, 84),
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: const Color.fromARGB(255, 255, 163, 132).withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(3),
                  },
                  border: TableBorder.symmetric(
                    inside: BorderSide(color: Colors.grey.shade300),
                  ),
                  children: [
                    const TableRow(
                      decoration: BoxDecoration(color: Color(0xFFFFE0B2)),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Center(
                            child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Center(
                            child: Text('Price (THB)', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    ...monthlyData.map(
                      (data) => TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Center(child: Text(data['month'])),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: TextField(
                              controller: data['controller'],
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                suffixText: 'THB',
                                fillColor: Colors.white,
                                filled: true,
                              ),
                              onChanged: (value) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            '${total.toStringAsFixed(2)} THB',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                    ElevatedButton(
                    onPressed: _saveData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 255, 109, 65),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: (index) {
          setState(() => _currentIndex = index);
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        shape: const CircleBorder(),
        onPressed: () async {
          final newDevice = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddDevicePage()),
          );
          if (newDevice != null) {
            setState(() {
              _devices.add(newDevice);
            });
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}