import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StudentStorage {
  static const String _key = "students";

  // Load students
  static Future<List<Map<String, String>>> loadStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data != null) {
      return List<Map<String, String>>.from(json.decode(data));
    }
    return [];
  }

  // Save students
  static Future<void> saveStudents(List<Map<String, String>> students) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(students));
  }
}
