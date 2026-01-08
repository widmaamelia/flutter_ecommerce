import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../services/review_service.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final bool isAdmin;

  const ProductDetailPage({
    Key? key,
    required this.product,
    required this.isAdmin,
  }) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final ReviewService _reviewService = ReviewService();

  late Future<List<ReviewModel>> reviews;
  final TextEditingController reviewCtrl = TextEditingController();
  int rating = 5;

  // ===== TEMA WARNA KONSISTEN =====
  final Color primaryDark = const Color(0xFF121212);
  final Color accentColor = const Color(0xFFFF8F00);
  final Color bgColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    reviews = _reviewService.getReviewsByProduct(widget.product.id);
  }

  void refresh() {
    setState(() {
      reviews = _reviewService.getReviewsByProduct(widget.product.id);
    });
  }

  void addReview() async {
    if (reviewCtrl.text.isEmpty) return;

    final review = ReviewModel(
      productId: widget.product.id,
      review: reviewCtrl.text,
      rating: rating,
    );

    final success = await _reviewService.postReview(review);

    if (!mounted) return;

    if (success) {
      reviewCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review added successfully')),
      );
      refresh();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add review')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: IconThemeData(color: primaryDark),
        title: Text(
          'DETAILS',
          style: TextStyle(
            color: primaryDark,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ===== INFO PRODUK (PREMIUM LOOK) =====
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        p.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Icon(Icons.bookmark_border_rounded, color: accentColor),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Rp ${p.price}',
                  style: TextStyle(
                    fontSize: 20,
                    color: accentColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Divider(),
                ),
                const Text(
                  "DESCRIPTION",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  p.description ?? 'No description available for this item.',
                  style: TextStyle(
                    fontSize: 15, 
                    color: Colors.grey[800],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // ===== FORM REVIEW (KHUSUS CUSTOMER) =====
          if (!widget.isAdmin) ...[
            const Text(
              "LEAVE A REVIEW",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: reviewCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Share your experience...',
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      const Text("Rating: ", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      DropdownButton<int>(
                        value: rating,
                        underline: const SizedBox(),
                        icon: Icon(Icons.star_rounded, color: accentColor),
                        items: [1, 2, 3, 4, 5]
                            .map((v) => DropdownMenuItem(
                                  value: v,
                                  child: Text("$v Stars", style: const TextStyle(fontWeight: FontWeight.bold)),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => rating = v ?? 5),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: addReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("SUBMIT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],

          // ===== LIST REVIEW =====
          Row(
            children: [
              const Text(
                'USER REVIEWS',
                style: TextStyle(
                  fontSize: 13, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Divider(color: Colors.grey[300])),
            ],
          ),

          const SizedBox(height: 15),

          FutureBuilder<List<ReviewModel>>(
            future: reviews,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: accentColor));
              }

              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: const Center(
                    child: Text('No reviews yet. Be the first!'),
                  ),
                );
              }

              return Column(
                children: data.map((r) => _buildReviewCard(r)).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ===== WIDGET REVIEW CARD (SAMA DENGAN STYLE PROFILE INFO) =====
  Widget _buildReviewCard(ReviewModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < r.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: accentColor,
                    size: 18,
                  );
                }),
              ),
              Text(
                "Verified User",
                style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            r.review,
            style: TextStyle(
              fontSize: 14,
              color: primaryDark.withOpacity(0.8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}