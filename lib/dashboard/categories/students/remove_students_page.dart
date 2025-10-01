import 'package:flutter/material.dart';
import 'student_storage.dart';

class RemoveStudentsPage extends StatefulWidget {
  @override
  _RemoveStudentsPageState createState() => _RemoveStudentsPageState();
}

class _RemoveStudentsPageState extends State<RemoveStudentsPage> {
  List<Map<String, String>> students = [];

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    students = await StudentStorage.loadStudents();
    setState(() {});
  }

  Future<void> removeStudent(int index) async {
    students.removeAt(index);
    await StudentStorage.saveStudents(students);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Remove Students")),
      body: students.isEmpty
          ? const Center(child: Text("No students found."))
          : ListView.builder(
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          return ListTile(
            leading: CircleAvatar(child: Text(student["roll"]![0])),
            title: Text(student["name"]!),
            subtitle: Text("Roll No: ${student["roll"]}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => removeStudent(index),
            ),
          );
        },
      ),
    );
  }
}
