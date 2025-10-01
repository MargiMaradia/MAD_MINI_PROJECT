import 'package:flutter/material.dart';

class TimetableActivity extends StatelessWidget {
  const TimetableActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      "Sports Day Schedule",
      "Guest Lecture on AI",
      "Cultural Fest Rehearsals",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Timetable Activities")),
      body: ListView.builder(
        itemCount: activities.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: const Icon(Icons.event),
              title: Text(activities[index]),
            ),
          );
        },
      ),
    );
  }
}
