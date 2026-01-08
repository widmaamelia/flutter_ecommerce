import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;

  // Constructor tetap menggunakan const (bawaan flutter), 
  // namun semua di dalam build dan UI sudah dihapus const-nya.
  const ProductFormPage({this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  // Palet warna Slate & Emerald
  final Color darkSlate = Color(0xFF1E293B);
  final Color emeraldAccent = Color(0xFF10B981);
  final Color fieldBg = Color(0xFFF1F5F9);

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      nameCtrl.text = widget.product!.name;
      priceCtrl.text = widget.product!.price.toString();
      descCtrl.text = widget.product!.description ?? '';
    }
  }
void save() async {
  final name = nameCtrl.text.trim();
  final price = double.tryParse(priceCtrl.text) ?? 0;
  final desc = descCtrl.text.trim();

  if (name.isEmpty || price <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nama dan harga wajib diisi'),
        backgroundColor: Colors.redAccent,
      ),
    );
    return;
  }

  bool success;

  if (widget.product == null) {
    // CREATE
    success = await ProductService.createProduct(
      name: name,
      price: price,
      description: desc.isEmpty ? null : desc,
    );
  } else {
    // UPDATE
    success = await ProductService.updateProduct(
      id: widget.product!.id,
      name: name,
      price: price,
      description: desc.isEmpty ? null : desc,
    );
  }

  if (success) {
    Navigator.pop(context);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal menyimpan produk'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: darkSlate, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.product == null ? 'Tambah Produk' : 'Edit Produk',
          style: TextStyle(
            color: darkSlate,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Visual
            Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: emeraldAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.product == null ? Icons.add_shopping_cart_rounded : Icons.edit_note_rounded,
                  size: 40,
                  color: emeraldAccent,
                ),
              ),
            ),
            
            SizedBox(height: 40),

            // Label & Field Nama
            _buildLabel("Nama Produk"),
            _buildTextField(
              controller: nameCtrl,
              hint: "Masukkan nama produk",
              icon: Icons.inventory_2_outlined,
            ),

            SizedBox(height: 20),

            // Label & Field Harga
            _buildLabel("Harga Produk (Rp)"),
            _buildTextField(
              controller: priceCtrl,
              hint: "Contoh: 15000",
              icon: Icons.payments_outlined,
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: 20),

            // Label & Field Deskripsi
            _buildLabel("Deskripsi (Opsional)"),
            _buildTextField(
              controller: descCtrl,
              hint: "Berikan detail singkat mengenai produk...",
              icon: Icons.description_outlined,
              maxLines: 4,
            ),

            SizedBox(height: 40),

            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkSlate,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  widget.product == null ? 'Simpan Produk' : 'Simpan Perubahan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Tombol Batal
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Batalkan",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk Label
  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: darkSlate,
          fontSize: 14,
        ),
      ),
    );
  }

  // Widget Helper untuk TextField Modern
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 70 : 0), // Posisi ikon di atas jika multiline
          child: Icon(icon, color: darkSlate.withOpacity(0.5), size: 20),
        ),
        filled: true,
        fillColor: fieldBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: emeraldAccent.withOpacity(0.3), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }
}