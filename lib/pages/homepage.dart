import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc234_proj_g1/components/custom_appbar.dart';
import 'package:csc234_proj_g1/components/custom_bottom_navbar.dart';
import 'package:csc234_proj_g1/components/goal_pop.dart';
import 'package:csc234_proj_g1/models/device.dart';
import 'package:csc234_proj_g1/pages/add_device.dart';
import 'package:csc234_proj_g1/pages/edit_device.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:csc234_proj_g1/components/background_scaffold.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  double _totalMonthlyCost = 0.0;
  double? _goalBudget;
  double? _electricityRate;
  List<Device> _devices = [];
  String _selectedSeason = 'Select Seasons'; // Default season
  final Map<String, double> _seasonMultipliers = {
    'Normal': 1.0,
    'Summer': 1.15, // +15% in summer
    'Rainy': 1.05, // +5% in rainy season
    'Winter': 0.95, // -5% in winter
  };

  @override
  void initState() {
    super.initState();
    _loadGoalData();
  }

  Future<void> _loadGoalData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc =
          await FirebaseFirestore.instance
              .collection('userGoals')
              .doc(user.uid)
              .get();
      if (doc.exists) {
        setState(() {
          _electricityRate = doc.data()?['rate']?.toDouble();
          _goalBudget = doc.data()?['budget']?.toDouble();
        });
      }
    }
  }

  Future<void> _saveGoalData(double rate, double budget) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('userGoals')
          .doc(user.uid)
          .set({
            'rate': rate,
            'budget': budget,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      setState(() {
        _electricityRate = rate;
        _goalBudget = budget;
      });
    }
  }

  void _calculateTotalCost() {
    _totalMonthlyCost = 0.0;
    final rate = _electricityRate ?? 3.98;
    final multiplier = _seasonMultipliers[_selectedSeason] ?? 1.0;

    for (var device in _devices) {
      final dailyWh = device.powerUnit * device.usageTime;
      final monthlyCost = (dailyWh * 30 / 1000 * rate) * multiplier;
      _totalMonthlyCost += monthlyCost;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const CustomAppBar(),
      body: SizedBox(
        height: MediaQuery.of(context).size.height, // Ensures full height
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Smarter Living',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              _buildGoalCard(),
              const SizedBox(height: 24),

              // Graph Record section
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: StreamBuilder<DocumentSnapshot>(
                  stream:
                      FirebaseAuth.instance.currentUser != null
                          ? FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .collection('electricityRecords')
                              .doc('2025')
                              .snapshots()
                          : null,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Graph Record',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'No record found for 2025',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 0, 0, 0),
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    final data = snapshot.data!.data() as Map<String, dynamic>;
                    final monthsData =
                        data['months'] as Map<String, dynamic>? ?? {};

                    // Prepare spots for the chart
                    final spots =
                        [
                          'JAN',
                          'FEB',
                          'MAR',
                          'APR',
                          'MAY',
                          'JUN',
                          'JUL',
                          'AUG',
                          'SEP',
                          'OCT',
                          'NOV',
                          'DEC',
                        ].asMap().entries.map((entry) {
                          final price =
                              (monthsData[entry.value] as num?)?.toDouble() ??
                              0.0;
                          return FlSpot(entry.key.toDouble(), price);
                        }).toList();

                    // Calculate max Y value with some padding
                    final maxY =
                        spots.fold(
                          1000.0,
                          (max, spot) => spot.y > max ? spot.y : max,
                        ) *
                        1.2;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Graph Record',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 150,
                          child: LineChart(
                            LineChartData(
                              gridData: FlGridData(show: false),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 30,
                                    getTitlesWidget: (value, meta) {
                                      const months = [
                                        // 'J',
                                        // 'F',
                                        // 'M',
                                        // 'A',
                                        // 'M',
                                        // 'J',
                                        // 'J',
                                        // 'A',
                                        // 'S',
                                        // 'O',
                                        // 'N',
                                        // 'D',
                                      ];
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          top: 8.0,
                                        ),
                                        child: Text(
                                          value.toInt() < months.length
                                              ? months[value.toInt()]
                                              : '',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              borderData: FlBorderData(
                                show: true,
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              minX: 0,
                              maxX: 11,
                              minY: 0,
                              maxY: maxY,
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: true,
                                  color: Colors.orange,
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.orange.withOpacity(0.1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // const SizedBox(height: 8),
                        Center(
                          child: Text(
                            '2025 Electricity Cost',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // My Devices section
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: _buildDevicesSectionContent(),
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
            MaterialPageRoute(builder: (context) => const AddDevicePage()),
          );
          if (newDevice != null) {
            setState(() {
              _devices.add(newDevice);
              _calculateTotalCost();
            });
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildGoalCard() {
    return Card(
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Goal This Month:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _goalBudget == null
                ? ElevatedButton(
                  onPressed: () async {
                    final result = await showDialog(
                      context: context,
                      builder:
                          (context) => GoalPop(
                            initialRate: _electricityRate,
                            initialBudget: _goalBudget,
                          ),
                    );
                    if (result != null) {
                      await _saveGoalData(result['rate'], result['budget']);
                      _calculateTotalCost();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  child: const Text(
                    ('Set Your Goal'),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                : Column(
                  children: [
                    LinearProgressIndicator(
                      value: (_totalMonthlyCost / _goalBudget!).clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _totalMonthlyCost > _goalBudget!
                            ? Colors.red
                            : Colors.green,
                      ),
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(_totalMonthlyCost / _goalBudget! * 100).toStringAsFixed(1)}% '
                      '(${_totalMonthlyCost.toStringAsFixed(2)}/${_goalBudget!.toStringAsFixed(2)} THB)',
                      style: TextStyle(
                        fontSize: 16,
                        color:
                            _totalMonthlyCost > _goalBudget!
                                ? Colors.red
                                : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final result = await showDialog(
                          context: context,
                          builder:
                              (context) => GoalPop(
                                initialRate: _electricityRate,
                                initialBudget: _goalBudget,
                              ),
                        );
                        if (result != null) {
                          await _saveGoalData(result['rate'], result['budget']);
                          _calculateTotalCost();
                        }
                      },
                      child: const Text('Edit Goal'),
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevicesSectionContent() {
    final user = FirebaseAuth.instance.currentUser;
    final rate = _electricityRate ?? 3.98;

    if (user == null) {
      return Center(
        child: Text(
          'Please log in to view your devices.',
          style: TextStyle(color: Colors.black.withOpacity(0.7)),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('devices')
              .where('userId', isEqualTo: user.uid)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading devices: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Devices',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  TextButton.icon(
                    onPressed: () async {
                      final newDevice = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddDevicePage(),
                        ),
                      );
                      if (newDevice != null) {
                        setState(() {
                          _devices.add(newDevice);
                          _calculateTotalCost();
                        });
                      }
                    },
                    icon: const Icon(Icons.add, size: 18, color: Colors.orange),
                    label: const Text(
                      'Add',
                      style: TextStyle(color: Color.fromARGB(255, 255, 153, 0)),
                    ),
                  ),
                ],
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No devices added yet. Click + to add devices.',
                    style: TextStyle(color: Colors.black.withOpacity(0.7)),
                  ),
                ),
              ),
            ],
          );
        }

        _devices =
            snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Device(
                id: doc.id,
                name: data['name'] ?? '',
                details: data['details'] ?? '',
                usageTime: data['usageTime']?.toInt() ?? 0,
                powerUnit: data['powerUnit']?.toInt() ?? 0,
                userId: data['userId'] ?? '',
                createdAt:
                    (data['createdAt'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
              );
            }).toList();

        _calculateTotalCost();

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Devices',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final newDevice = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AddDevicePage()),
                    );
                    if (newDevice != null) {
                      setState(() {
                        _devices.add(newDevice);
                        _calculateTotalCost();
                      });
                    }
                  },
                  icon: const Icon(Icons.add, size: 18, color: Colors.orange),
                  label: const Text(
                    'Add',
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              ],
            ),
            Container(
              height: 30, 
              padding: const EdgeInsets.symmetric(horizontal: 12), 
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6), 
                border: Border.all(color: Colors.grey.withOpacity(0.5)),
              ),
              child: DropdownButton<String>(
                value: _selectedSeason,
                underline: Container(), 
                isExpanded: true, 
                items: const [
                  DropdownMenuItem(
                    value: 'Select Seasons',
                    child: Text(
                      'Select Seasons',
                      style: TextStyle(fontSize: 12), // Smaller font size
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Normal',
                    child: Text(
                      'Normal Season',
                      style: TextStyle(fontSize: 12, color: Color.fromARGB(255, 60, 60, 60)), // Smaller font size
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Summer',
                    child: Text(
                      'Summer (15% more)',
                      style: TextStyle(fontSize: 12, color: Color.fromARGB(255, 255, 54, 54)), // Smaller font size
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Rainy',
                    child: Text(
                      'Rainy Season (5% more)',
                      style: TextStyle(fontSize: 12, color: Color.fromARGB(255, 0, 64, 213)), // Smaller font size
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Winter',
                    child: Text(
                      'Winter (5% less)',
                      style: TextStyle(fontSize: 12, color: Color.fromARGB(255, 106, 158, 255)), // Smaller font size
                    ),
                  ),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedSeason = newValue ?? 'Normal';
                    _calculateTotalCost();
                  });
                },
                icon: const Icon(
                  Icons.arrow_drop_down,
                  color: Colors.orange,
                ), // Custom dropdown icon
                dropdownColor: Colors.white, // Dropdown background color
                style: const TextStyle(
                  fontSize: 10, // Smaller font size for selected value
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ..._devices.map((device) {
              final dailyWh = device.powerUnit * device.usageTime;
              final monthlyCost = (dailyWh * 30 / 1000 * rate);

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: const Color.fromARGB(255, 246, 246, 246),
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 230, 230, 230),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.devices, //camera
                          size: 45,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (device.details.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  device.details,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            _buildDeviceInfoRow(
                              'Power',
                              '${device.powerUnit} W',
                            ),
                            const SizedBox(height: 4),
                            _buildDeviceInfoRow(
                              'Usage',
                              '~${device.usageTime} hrs/day',
                            ),
                            const SizedBox(height: 4),
                            _buildDeviceInfoRow(
                              'Cost',
                              '${monthlyCost.toStringAsFixed(2)} THB/month',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        color: const Color.fromARGB(255, 0, 0, 0),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => EditDevicePage(
                                    device: device,
                                    deviceId: device.id,
                                  ),
                            ),
                          ).then((_) => setState(() {}));
                        },
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Monthly Cost:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_totalMonthlyCost.toStringAsFixed(2)} THB',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDeviceInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}