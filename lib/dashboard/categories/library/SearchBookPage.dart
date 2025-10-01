import 'package:flutter/material.dart';
import 'BookDetailActivity.dart';

class SearchBookActivity extends StatefulWidget {
  @override
  _SearchBookActivityState createState() => _SearchBookActivityState();
}

class _SearchBookActivityState extends State<SearchBookActivity> {
  final List<Map<String, String>> dummyBooks = [
    {
      'title': 'Flutter for Beginners',
      'author': 'John Doe',
      'description': 'A beginner-friendly guide to learn Flutter.',
      'category': 'Programming',
      'rating': '4.5'
    },
    {
      'title': 'Machine Learning Basics',
      'author': 'Michael Clark',
      'description': 'Understand ML concepts with easy examples.',
      'category': 'AI/ML',
      'rating': '4.2'
    },
  ];

  String query = "";

  @override
  Widget build(BuildContext context) {
    final results = dummyBooks
        .where((book) =>
        book['title']!.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Search Books")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              decoration: const InputDecoration(
                  labelText: "Search", prefixIcon: Icon(Icons.search)),
              onChanged: (val) {
                setState(() {
                  query = val;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, index) {
                final book = results[index];
                return ListTile(
                  leading: const Icon(Icons.book, color: Colors.indigo),
                  title: Text(book['title']!),
                  subtitle: Text("Author: ${book['author']}"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BookDetailActivity(book: book)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
