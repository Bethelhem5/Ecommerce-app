import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../ui/image_helper.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;
  List<ReviewModel> _reviews = [];

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final response =
          await ApiClient().dio.get('/api/reviews/product/${widget.product.id}');
      setState(() {
        _reviews = (response.data['reviews'] as List)
            .map((e) => ReviewModel.fromJson(e))
            .toList();
      });
    } catch (e) {
      debugPrint('Failed to load reviews: $e');
    }
  }

  Future<void> _submitReview() async {
    if (_commentController.text.isEmpty) return;
    try {
      await ApiClient().dio.post('/api/reviews/add', data: {
        'productId': widget.product.id,
        'rating': _rating,
        'comment': _commentController.text,
      });
      _commentController.clear();
      await _loadReviews();
    } catch (e) {
      debugPrint('Failed to submit review: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.grey[850],
        foregroundColor: Colors.white,
        title: Text(widget.product.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
  ImageHelper.resolve(widget.product.image),
  width: double.infinity,
  height: 200,
  fit: BoxFit.contain,
  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 60),
),

            const SizedBox(height: 12),
            Text(widget.product.description),
            const SizedBox(height: 8),
            Text('\$${widget.product.price.toStringAsFixed(2)}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange),
                const SizedBox(width: 4),
                Text(widget.product.avgRating.toStringAsFixed(1)),
              ],
            ),
            const Divider(height: 32),

            // Reviews
            const Text('Reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_reviews.isEmpty)
              const Text('No reviews yet.')
            else
              ..._reviews.map(
                (r) => ListTile(
                  title: Text(r.user),
                  subtitle: Text(r.comment),
                  trailing: Text('⭐ ${r.rating}'),
                ),
              ),
            const Divider(height: 32),

            // Add Review
            const Text('Add Review',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Rating: '),
                DropdownButton<int>(
                  value: _rating,
                  items: List.generate(
                    5,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1} ⭐'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) setState(() => _rating = value);
                  },
                ),
              ],
            ),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Comment',
                fillColor: Colors.white,
                filled: true,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _submitReview,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[850],
                  foregroundColor: Colors.white),
              child: const Text('Submit Review'),
            ),
          ],
        ),
      ),
    );
  }
}
