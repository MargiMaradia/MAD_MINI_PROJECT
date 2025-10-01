import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/firebase_service.dart';

class TimetablePage extends StatelessWidget {
  const TimetablePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Timetable",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseService.getCollectionStream('timetable'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 64,
                    color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No timetable found',
                    style: TextStyle(
                      fontSize: 18,
                      color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a schedule to get started',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }
          final docs = snapshot.data!.docs;
          
          // Group by day
          final Map<String, List<QueryDocumentSnapshot>> groupedByDay = {};
          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final day = data['day']?.toString() ?? 'Unknown';
            if (!groupedByDay.containsKey(day)) {
              groupedByDay[day] = [];
            }
            groupedByDay[day]!.add(doc);
          }

          // Sort days
          final dayOrder = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
          final sortedDays = groupedByDay.keys.toList()
            ..sort((a, b) {
              final aIndex = dayOrder.indexOf(a);
              final bIndex = dayOrder.indexOf(b);
              if (aIndex == -1) return 1;
              if (bIndex == -1) return -1;
              return aIndex.compareTo(bIndex);
            });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDays.length,
            itemBuilder: (context, index) {
              final day = sortedDays[index];
              final daySchedules = groupedByDay[day]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 8, bottom: 8, top: index == 0 ? 0 : 16),
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.grey[800],
                      ),
                    ),
                  ),
                  ...daySchedules.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildScheduleCard(context, data, isDarkMode);
                  }).toList(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context, Map<String, dynamic> data, bool isDarkMode) {
    final subject = data['subject']?.toString() ?? 'Unknown Subject';
    final teacher = data['teacher']?.toString() ?? 'N/A';
    final room = data['room']?.toString() ?? 'N/A';
    final startTime = data['startTime']?.toString() ?? '';
    final endTime = data['endTime']?.toString() ?? '';
    final classLevel = data['classLevel']?.toString() ?? '';
    final department = data['department']?.toString() ?? '';
    final semester = data['semester']?.toString() ?? '';
    final lectureType = data['lectureType']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$startTime - $endTime',
                    style: const TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (lectureType.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getLectureTypeColor(lectureType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      lectureType,
                      style: TextStyle(
                        color: _getLectureTypeColor(lectureType),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              subject,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.grey[900],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  teacher,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.meeting_room, size: 16, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'Room $room',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ],
            ),
            if (classLevel.isNotEmpty || department.isNotEmpty || semester.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.school, size: 16, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [classLevel, department, semester].where((s) => s.isNotEmpty).join(' • '),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getLectureTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'theory':
        return Colors.blue;
      case 'practical':
        return Colors.green;
      case 'lab':
        return Colors.orange;
      case 'tutorial':
        return Colors.purple;
      case 'workshop':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
