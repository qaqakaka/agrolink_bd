import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cropservice.dart';

class RatingScreen extends StatefulWidget {
  final String cropId;
  const RatingScreen({super.key, required this.cropId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int rating = 0;
  final _commentController = TextEditingController();

  Future<void> _submitRating() async {
    if (rating == 0) return;
    await context.read<CropService>().addRating(widget.cropId, rating, _commentController.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rate Crop')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Text('Rate Quality', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Slider(
              value: rating.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              label: rating.toString(),
              onChanged: (v) => setState(() => rating = v.round()),
            ),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                labelText: 'Comment',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              maxLines: 3,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _submitRating,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 8,
                ),
                child: const Text(
                  'Submit Rating',
                  style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
