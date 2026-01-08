import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import 'product_form_page.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> products;
  bool isAdmin = false;
  int? userId;

  final Color primaryDark = const Color(0xFF121212);
  final Color accentColor = const Color(0xFFFF8F00);
  final Color bgColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    products = ProductService.getProducts();
    loadUser();
  }

  void loadUser() async {
    final profile = await AuthService.getProfile();
    if (!mounted) return;

    setState(() {
      isAdmin = profile?['role'] == 'admin';
      userId = profile?['id'];
    });
  }

  void refresh() {
    setState(() {
      products = ProductService.getProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Daftar Produk',
          style: TextStyle(
            color: primaryDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: primaryDark),
            onPressed: refresh,
          )
        ],
      ),

      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: primaryDark,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProductFormPage(),
                  ),
                );
                refresh();
              },
              child: Icon(Icons.add, color: accentColor),
            )
          : null,

      body: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: accentColor),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Gagal memuat data produk',
                style: TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada produk',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final p = data[i];

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),

                  // 🔥 SATU-SATUNYA PERUBAHAN DI SINI
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: p,
                          isAdmin: isAdmin, // ✅ KUNCI
                        ),
                      ),
                    );
                  },

                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: primaryDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      color: accentColor,
                      size: 30,
                    ),
                  ),
                  title: Text(
                    p.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  subtitle: Text(
                    'Rp ${p.price}',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  trailing: isAdmin
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _actionBtn(
                              Icons.edit,
                              Colors.blueGrey,
                              () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductFormPage(product: p),
                                  ),
                                );
                                refresh();
                              },
                            ),
                            const SizedBox(width: 8),
                            _actionBtn(
                              Icons.delete,
                              Colors.redAccent,
                              () => _confirmDelete(p),
                            ),
                          ],
                        )
                      : ElevatedButton.icon(
                          onPressed: () async {
                            if (userId == null) return;

                            final success =
                                await CartService.addToCart(
                              userId: userId!,
                              productId: p.id,
                              quantity: 1,
                            );

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? '${p.name} ditambahkan ke keranjang'
                                      : 'Gagal menambahkan ke keranjang',
                                ),
                                backgroundColor: success
                                    ? Colors.green
                                    : Colors.redAccent,
                              ),
                            );
                          },
                          icon: const Icon(
                              Icons.add_shopping_cart_rounded),
                          label: const Text('Keranjang'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _actionBtn(
      IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  void _confirmDelete(Product p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus ${p.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ProductService.deleteProduct(p.id);
              refresh();
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
