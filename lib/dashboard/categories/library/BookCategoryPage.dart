import 'package:flutter/material.dart';
import 'BookDetailActivity.dart';

class BookCategoryActivity extends StatelessWidget {
  final Map<String, List<Map<String, String>>> dummyCategories = {
    "Programming": [
      {
        'title': 'Flutter for Beginners',
        'author': 'John Doe',
        'description': 'A beginner-friendly guide to learn Flutter.',
        'category': 'Programming',
        'rating': '4.5'
      },
      {
        'title': 'Advanced Dart',
        'author': 'Jane Smith',
        'description': 'Deep dive into Dart programming concepts.',
        'category': 'Programming',
        'rating': '4.8'
      }
    ],
    "AI/ML": [
      {
        'title': 'Machine Learning Basics',
        'author': 'Michael Clark',
        'description': 'Understand ML concepts with easy examples.',
        'category': 'AI/ML',
        'rating': '4.2'
      }
    ]
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Categories")),
      body: ListView(
        children: dummyCategories.keys.map((category) {
          return ExpansionTile(
            leading: const Icon(Icons.category, color: Colors.indigo),
            title: Text(category,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            children: dummyCategories[category]!
                .map((book) => ListTile(
              title: Text(book['title']!),
              subtitle: Text("Author: ${book['author']}"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BookDetailActivity(book: book)),
                );
              },
            ))
                .toList(),
          );
        }).toList(),
      ),
    );
  }
}
