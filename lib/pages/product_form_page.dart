import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product; // ⬅️ optional (null = tambah, ada = edit)

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descController = TextEditingController();

  final String productBaseUrl = 'http://172.20.10.3:3100';

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();

    /// ===== AUTO FILL SAAT EDIT =====
    if (isEdit) {
      nameController.text = widget.product!.name;
      priceController.text = widget.product!.price.toString();
      stockController.text = widget.product!.stock.toString();
      descController.text = widget.product!.description;
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  Future<void> submitProduct() async {
    if (nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        stockController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    final body = jsonEncode({
      'name': nameController.text,
      'price': int.parse(priceController.text),
      'stock': int.parse(stockController.text),
      'description': descController.text,
    });

    /// ===== CREATE / UPDATE =====
    if (isEdit) {
      await http.put(
        Uri.parse('$productBaseUrl/products/${widget.product!.id}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    } else {
      await http.post(
        Uri.parse('$productBaseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEdit
              ? 'Produk berhasil diperbarui'
              : 'Produk berhasil ditambahkan',
        ),
      ),
    );

    Navigator.pop(context); // ⬅️ balik ke ProductPage (auto refresh)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8F8),
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// ===== FORM CARD =====
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: _inputDecoration(
                        'Nama Produk', Icons.shopping_bag),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration:
                        _inputDecoration('Harga', Icons.attach_money),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration:
                        _inputDecoration('Stok', Icons.inventory_2),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration:
                        _inputDecoration('Deskripsi', Icons.description),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ===== SAVE BUTTON =====
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: submitProduct,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isEdit ? 'Update Produk' : 'Simpan Produk',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
