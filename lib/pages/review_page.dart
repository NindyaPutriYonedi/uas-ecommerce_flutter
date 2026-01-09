import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReviewPage extends StatefulWidget {
  final int productId;
  const ReviewPage({super.key, required this.productId});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final textController = TextEditingController();
  int rating = 5;

  Future<void> submitReview() async {
    if (textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review tidak boleh kosong')),
      );
      return;
    }

    await http.post(
      Uri.parse('http://172.20.10.3:5100/review'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'product_id': widget.productId,
        'review_text': textController.text,
        'rating': rating,
      }),
    );

    textController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Review berhasil dikirim')),
    );

    Navigator.pop(context);
  }

  Widget buildStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (i) => IconButton(
          icon: Icon(
            i < rating ? Icons.star_rounded : Icons.star_border_rounded,
            size: 32,
            color: Colors.orangeAccent,
          ),
          onPressed: () {
            setState(() => rating = i + 1);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8F8),
      appBar: AppBar(
        title: const Text('Tambah Review'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ===== TITLE =====
            const Text(
              'Bagikan pengalamanmu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Review kamu membantu pembeli lain',
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 24),

            /// ===== STAR RATING =====
            Center(child: buildStars()),

            const SizedBox(height: 24),

            /// ===== REVIEW INPUT =====
            TextField(
              controller: textController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Tulis review kamu di sini...',
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            /// ===== SUBMIT BUTTON =====
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: submitReview,
                child: const Text(
                  'Kirim Review',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
