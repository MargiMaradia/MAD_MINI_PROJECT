import 'package:flutter/material.dart';

class CommentActivity extends StatelessWidget {
  final Map<String, String> discussion;

  const CommentActivity({super.key, required this.discussion});

  @override
  Widget build(BuildContext context) {
    final comments = [
      {"user": "Alice", "comment": "I like Flutter!"},
      {"user": "Bob", "comment": "React Native has more libraries."},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(discussion['title'] ?? "Discussion")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: comments.length,
              itemBuilder: (context, index) {
                final c = comments[index];
                return ListTile(
                  title: Text(c['user']!),
                  subtitle: Text(c['comment']!),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/addComment'),
              child: const Text("Add Comment"),
            ),
          ),
        ],
      ),
    );
  }
}
