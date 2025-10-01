import 'package:flutter/material.dart';

class ReviewActivity extends StatefulWidget {
  final String bookTitle;

  const ReviewActivity({Key? key, required this.bookTitle}) : super(key: key);

  @override
  _ReviewActivityState createState() => _ReviewActivityState();
}

class _ReviewActivityState extends State<ReviewActivity> {
  final List<String> reviews = [
    "Great book! Very helpful.",
    "Good explanations but could have more examples.",
  ];

  final TextEditingController _controller = TextEditingController();

  void addReview(String review) {
    setState(() {
      reviews.add(review);
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Reviews - ${widget.bookTitle}")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: reviews.length,
              itemBuilder: (_, index) => ListTile(
                leading: const Icon(Icons.comment, color: Colors.indigo),
                title: Text(reviews[index]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                    const InputDecoration(labelText: "Write a review"),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.indigo),
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      addReview(_controller.text);
                    }
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
