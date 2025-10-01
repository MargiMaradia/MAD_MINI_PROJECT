import 'package:flutter/material.dart';

class BookActivity extends StatelessWidget {
  const BookActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      "Issued: Flutter Basics",
      "Returned: Clean Code",
      "Reserved: AI in Education",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Book Activity")),
      body: ListView.builder(
        itemCount: activities.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(activities[index]),
            ),
          );
        },
      ),
    );
  }
}
