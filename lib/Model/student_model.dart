// lib/student_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  final String id;
  final String name;
  final String roll;
  final String department;

  StudentModel({
    required this.id,
    required this.name,
    required this.roll,
    required this.department,
  });

  
  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return StudentModel(
      id: doc.id,
      name: data['name'] ?? '',
      roll: data['roll'] ?? '',
      department: data['department'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'roll': roll,
      'department': department,
      'timestamp': FieldValue.serverTimestamp(), 
    };
  }
}
