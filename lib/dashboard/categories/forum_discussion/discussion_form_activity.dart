import 'package:flutter/material.dart';

class DiscussionFormActivity extends StatelessWidget {
  final List<Map<String, String>> discussions = [
    {"title": "Flutter vs React Native", "author": "Alice"},
    {"title": "Best resources for AI", "author": "Bob"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Discussions")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/addDiscussionForm'),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: discussions.length,
        itemBuilder: (context, index) {
          final disc = discussions[index];
          return ListTile(
            title: Text(disc['title']!),
            subtitle: Text("By ${disc['author']}"),
            onTap: () => Navigator.pushNamed(
              context,
              '/comments',
              arguments: disc,
            ),
          );
        },
      ),
    );
  }
}
