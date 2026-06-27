import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:student_info_app/Model/student_model.dart';

class StudentProvider extends ChangeNotifier {
  final CollectionReference _studentsCollection =
      FirebaseFirestore.instance.collection('students');

  Stream<List<StudentModel>> get studentStream {
    return _studentsCollection
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudentModel.fromFirestore(doc))
            .toList());
  }

  Future<void> addStudent(String name, String roll, String dept) async {
    try {
      StudentModel newStudent = StudentModel(
        id: '',
        name: name,
        roll: roll,
        department: dept,
      );
      
      await _studentsCollection.add(newStudent.toFirestore());
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
