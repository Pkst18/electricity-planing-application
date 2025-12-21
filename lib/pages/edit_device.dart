import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csc234_proj_g1/components/background_scaffold.dart';
import 'package:csc234_proj_g1/components/custom_appbar.dart';
import 'package:csc234_proj_g1/components/custom_bottom_navbar.dart';
import 'package:csc234_proj_g1/components/find_watt.dart';
import 'package:csc234_proj_g1/pages/add_device.dart';
import 'package:csc234_proj_g1/pages/homepage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/device.dart';

class EditDevicePage extends StatefulWidget {
  final Device device;
  final String deviceId;

  const EditDevicePage({Key? key, required this.device, required this.deviceId})
    : super(key: key);

  @override
  _EditDevicePageState createState() => _EditDevicePageState();
}

class _EditDevicePageState extends State<EditDevicePage> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _details;
  late int _usageTime;
  late double _powerInput;
  late String _selectedPowerUnit;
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
  static const double btuToW = 3.412142; // 1 W = 3.412142 BTU/h

  @override
  void initState() {
    super.initState();
    _name = widget.device.name;
    _details = widget.device.details;
    _usageTime = widget.device.usageTime;
    _powerInput = widget.device.powerUnit.toDouble();
    _selectedPowerUnit = 'W';
  }

  Future<void> _updateDevice() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // Convert power input to watts based on selected unit
    int powerInWatts;
    switch (_selectedPowerUnit) {
      case 'kW':
        powerInWatts = (_powerInput * kWToW).round();
        break;
      case 'BTU':
        powerInWatts = (_powerInput * btuToW).round();
        break;
      case 'W':
      default:
        powerInWatts = _powerInput.round();
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('devices')
          .doc(widget.deviceId)
          .update({
            'name': _name,
            'details': _details,
            'usageTime': _usageTime,
            'powerUnit': powerInWatts,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device updated successfully')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteDevice() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: const Text('Are you sure you want to delete this device?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('devices')
          .doc(widget.deviceId)
          .delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device deleted successfully')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: ${e.toString()}')));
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
                        'Edit Device',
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
                                  const SizedBox(height: 60),
                                  TextFormField(
                                    initialValue: _name,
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
                                    initialValue: _details,
                                    decoration: const InputDecoration(
                                      labelText: 'Details',
                                    ),
                                    onSaved: (value) => _details = value ?? '',
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    initialValue: _usageTime.toString(),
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
                                          initialValue: _powerInput.toString(),
                                          decoration: const InputDecoration(
                                            labelText: 'Power Value',
                                          ),
                                          keyboardType:
                                              TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          validator: (value) {
                                            if (value?.isEmpty ?? true)
                                              return 'Required';
                                            final num = double.tryParse(value!);
                                            if (num == null)
                                              return 'Enter valid number';
                                            if (num <= 0)
                                              return 'Must be greater than 0';
                                            return null;
                                          },
                                          onSaved:
                                              (value) =>
                                                  _powerInput = double.parse(
                                                    value ?? '0',
                                                  ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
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
                                              // Convert the current value to the new unit
                                              if (_selectedPowerUnit == 'kW' &&
                                                  value == 'W') {
                                                _powerInput =
                                                    _powerInput * kWToW;
                                              } else if (_selectedPowerUnit ==
                                                      'W' &&
                                                  value == 'kW') {
                                                _powerInput =
                                                    _powerInput / kWToW;
                                              } else if (_selectedPowerUnit ==
                                                      'BTU' &&
                                                  value == 'W') {
                                                _powerInput =
                                                    _powerInput / btuToW;
                                              } else if (_selectedPowerUnit ==
                                                      'W' &&
                                                  value == 'BTU') {
                                                _powerInput =
                                                    _powerInput * btuToW;
                                              } else if (_selectedPowerUnit ==
                                                      'kW' &&
                                                  value == 'BTU') {
                                                _powerInput =
                                                    (_powerInput * kWToW) *
                                                    btuToW;
                                              } else if (_selectedPowerUnit ==
                                                      'BTU' &&
                                                  value == 'kW') {
                                                _powerInput =
                                                    (_powerInput / btuToW) /
                                                    kWToW;
                                              }
                                              _selectedPowerUnit = value!;
                                            });
                                          },
                                        ),
                                      ),
                                      IconButton(
                                        alignment: Alignment.bottomRight,
                                        icon: const Icon(
                                          Icons.info_outline,
                                        ), // Added icon parameter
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
                                    onPressed: _updateDevice,
                                    child: const Text(
                                      'Update Device',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(
                                        double.infinity,
                                        50,
                                      ),
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                    onPressed: _deleteDevice,
                                    child: const Text(
                                      'Delete Device',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          //camera icon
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
                                  tooltip: 'Edit device photo',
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
