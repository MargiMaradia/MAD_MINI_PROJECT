import 'package:flutter/material.dart';

class BuySellBookDetailActivity extends StatelessWidget {
  final Map<String, String> book;

  const BuySellBookDetailActivity({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book['title'] ?? "Book Detail")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Author: ${book['author']}"),
            Text("Condition: ${book['condition']}"),
            Text("Price: ${book['price']}"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/reserveList'),
              child: const Text("View Reservations"),
            ),
          ],
        ),
      ),
    );
  }
}
