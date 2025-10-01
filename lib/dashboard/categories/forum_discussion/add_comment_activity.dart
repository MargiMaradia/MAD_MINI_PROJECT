import 'package:flutter/material.dart';

class AddCommentActivity extends StatelessWidget {
  final TextEditingController commentCtrl = TextEditingController();

  AddCommentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Comment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: commentCtrl, decoration: const InputDecoration(labelText: "Your Comment")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Post"),
            )
          ],
        ),
      ),
    );
  }
}
