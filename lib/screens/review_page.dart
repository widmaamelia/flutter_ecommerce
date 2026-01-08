import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../models/review.dart';

class ReviewPage extends StatefulWidget {
  final int productId;
  const ReviewPage({super.key, required this.productId});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final ReviewService _reviewService = ReviewService();
  late Future<List<ReviewModel>> _futureReviews;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  void _loadReviews() {
    _futureReviews =
        _reviewService.getReviewsByProduct(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ulasan Produk"),
      ),
      body: FutureBuilder<List<ReviewModel>>(
        future: _futureReviews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Gagal memuat ulasan"));
          }

          final reviews = snapshot.data ?? [];

          if (reviews.isEmpty) {
            return const Center(
              child: Text("Belum ada ulasan"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final r = reviews[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        i < r.rating
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 18,
                      ),
                    ),
                  ),
                  subtitle: Text(r.review),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add_comment),
        onPressed: _showAddReviewDialog,
      ),
    );
  }

  // ================= ADD REVIEW =================
  void _showAddReviewDialog() {
    final TextEditingController reviewCtrl =
        TextEditingController();
    int rating = 5;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Tambah Ulasan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reviewCtrl,
              decoration:
                  const InputDecoration(hintText: "Tulis ulasan"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: rating,
              items: [1, 2, 3, 4, 5]
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text("Rating $e"),
                    ),
                  )
                  .toList(),
              onChanged: (val) => rating = val ?? 5,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reviewCtrl.text.isEmpty) return;

              final review = ReviewModel(
                productId: widget.productId, // ✅ sesuai model
                review: reviewCtrl.text,
                rating: rating, // ✅ int
              );

              final success =
                  await _reviewService.postReview(review);

              if (!mounted) return;

              if (success) {
                Navigator.pop(context);
                setState(_loadReviews);
              }
            },
            child: const Text("Kirim"),
          ),
        ],
      ),
    );
  }
}
