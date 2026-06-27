import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_info_app/Model/student_model.dart';
import 'package:student_info_app/provider/student_provider.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rollController = TextEditingController();
  final TextEditingController _deptController = TextEditingController();

  void _saveData() async {
    final name = _nameController.text.trim();
    final roll = _rollController.text.trim();
    final dept = _deptController.text.trim();

    if (name.isEmpty || roll.isEmpty || dept.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('fill all fields before saving!')),
      );
      return;
    }

    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    
    try {
      await studentProvider.addStudent(name, roll, dept);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student Record Saved Successfully!')),
        );
      }

      _nameController.clear();
      _rollController.clear();
      _deptController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student info App'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Student Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rollController,
              decoration: const InputDecoration(labelText: 'Roll', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deptController,
              decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                child: const Text('Save Student info', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Saved Records:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            
            Expanded(
              child: Consumer<StudentProvider>(
                builder: (context, provider, child) {
                  return StreamBuilder<List<StudentModel>>(
                    stream: provider.studentStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return const Center(child: Text('Error loading data!'));
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final studentList = snapshot.data ?? [];
                      if (studentList.isEmpty) return const Center(child: Text('No records found.'));

                      return ListView.builder(
                        itemCount: studentList.length,
                        itemBuilder: (context, index) {
                          final student = studentList[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.blueAccent,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              title: Text('Name: ${student.name}'),
                              subtitle: Text('Roll: ${student.roll} | Dept: ${student.department}'),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
