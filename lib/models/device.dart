import 'package:cloud_firestore/cloud_firestore.dart';

class Device {
  final String id;  // Document ID from Firestore
  final String name;
  final String details;
  final int usageTime;  // Consider camelCase for Dart conventions
  final int powerUnit;  // Consider camelCase for Dart conventions
  final String userId;  // Reference to user who owns this device
  final DateTime createdAt;

  Device({
    required this.id,
    required this.name,
    required this.details,
    required this.usageTime,
    required this.powerUnit,
    required this.userId,
    required this.createdAt,
  });

  // Factory constructor for creating Device from Firestore document
  factory Device.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Device(
      id: doc.id,
      name: data['name'] ?? '',
      details: data['details'] ?? '',
      usageTime: data['usageTime'] ?? 0,
      powerUnit: data['powerUnit'] ?? 0,
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert Device to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'details': details,
      'usageTime': usageTime,
      'powerUnit': powerUnit,
      'userId': userId,
      'createdAt': createdAt,
    };
  }
}