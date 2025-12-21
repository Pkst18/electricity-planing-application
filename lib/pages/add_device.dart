import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc234_proj_g1/components/background_scaffold.dart';
import 'package:csc234_proj_g1/components/custom_appbar.dart';
import 'package:csc234_proj_g1/components/custom_bottom_navbar.dart';
import 'package:csc234_proj_g1/components/find_watt.dart';
import 'package:csc234_proj_g1/pages/homepage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/device.dart';

class AddDevicePage extends StatefulWidget {
  const AddDevicePage({super.key});

  @override
  _AddDevicePageState createState() => _AddDevicePageState();
}

class _AddDevicePageState extends State<AddDevicePage> {
  final _formKey = GlobalKey<FormState>();
  late String _name = '';
  late String _details = '';
  late int _usageTime = 0;
  late double _powerInput = 0; // Changed to double to handle decimal inputs
  late int _powerUnit = 0; // This will store the final value in watts
  String _selectedPowerUnit = 'W'; // Default selection (W, kW, BTU)
  int _currentIndex = 0;
  bool _isLoading = false;
  List<Device> _devices = [];

  File? _image;
  final _picker = ImagePicker();

  pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Conversion factors
  static const double kWToW = 1000;
  static const double btuToW = 0.29307107;

  Future<void> _saveDevice() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // Convert power input to watts based on selected unit
    switch (_selectedPowerUnit) {
      case 'kW':
        _powerUnit = (_powerInput * kWToW).round();
        break;
      case 'BTU':
        _powerUnit = (_powerInput / btuToW).round();
        break;
      case 'W':
      default:
        _powerUnit = _powerInput.round();
    }

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not logged in');

      final docRef = FirebaseFirestore.instance.collection('devices').doc();
      await docRef.set({
        'id': docRef.id,
        'name': _name,
        'details': _details,
        'usageTime': _usageTime,
        'powerUnit': _powerUnit, // This is now always in watts
        'userId': user.uid,
        'userMail': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device added successfully')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding device: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const CustomAppBar(),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                height: MediaQuery.of(context).size.height,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Add Device',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 60),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  const SizedBox(
                                    height: 60,
                                  ), // Space for the photo icon
                                  TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'Name',
                                    ),
                                    validator:
                                        (value) =>
                                            value?.isEmpty ?? true
                                                ? 'Required'
                                                : null,
                                    onSaved: (value) => _name = value ?? '',
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'Details',
                                    ),
                                    onSaved: (value) => _details = value ?? '',
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'Usage Time per Day (hours)',
                                    ),
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value?.isEmpty ?? true)
                                        return 'Required';
                                      return int.tryParse(value!) == null
                                          ? 'Enter valid number'
                                          : null;
                                    },
                                    onSaved:
                                        (value) =>
                                            _usageTime = int.parse(
                                              value ?? '0',
                                            ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          decoration: const InputDecoration(
                                            labelText: 'Power Unit',
                                          ),
                                          keyboardType:
                                              TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          validator: (value) {
                                            if (value?.isEmpty ?? true)
                                              return 'Required';
                                            return double.tryParse(value!) ==
                                                    null
                                                ? 'Enter valid number'
                                                : null;
                                          },
                                          onSaved:
                                              (value) =>
                                                  _powerInput = double.parse(
                                                    value ?? '0',
                                                  ),
                                        ),
                                      ),

                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 1,
                                        child: DropdownButtonFormField<String>(
                                          value: _selectedPowerUnit,
                                          decoration: const InputDecoration(
                                            labelText: 'Unit',
                                          ),
                                          dropdownColor: Colors.white,
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'W',
                                              child: Text('W'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'kW',
                                              child: Text('kW'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'BTU',
                                              child: Text('BTU'),
                                            ),
                                          ],
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedPowerUnit = value!;
                                            });
                                          },
                                        ),
                                      ),
                                      IconButton(
                                        alignment: Alignment.bottomRight,
                                        onPressed: () async {
                                          await showDialog(
                                            context: context,
                                            builder:
                                                (context) => AlertDialog(
                                                  title: const Text(
                                                    'Find Watt',
                                                  ),
                                                  content:
                                                      FindWattPop(), // Ensure this returns a valid widget
                                                ),
                                          );
                                        },
                                        icon: const Icon(Icons.info_outline),
                                        tooltip: 'Find Watt Information',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 30),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(
                                        double.infinity,
                                        50,
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                    onPressed: _saveDevice,
                                    child: const Text(
                                      'Save Device',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Centered camera icon
                          Positioned(
                            top: -50,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                width: 135,
                                height: 135,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color.fromARGB(
                                    255,
                                    230,
                                    230,
                                    230,
                                  ),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    pickImage();
                                  },
                                  icon: const Icon(Icons.add_a_photo, size: 50),
                                  tooltip: 'Add device photo',
                                ),
                              ),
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
            MaterialPageRoute(builder: (context) => const AddDevicePage()),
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