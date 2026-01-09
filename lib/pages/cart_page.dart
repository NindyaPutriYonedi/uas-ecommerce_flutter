import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CartPage extends StatefulWidget {
  final int userId;
  const CartPage({super.key, required this.userId});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final String cartBaseUrl = 'http://172.20.10.3:5200';
  final String productBaseUrl = 'http://172.20.10.3:3100';

  Map<String, dynamic>? cartData;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchCart();
  }

  Future<void> fetchCart() async {
    try {
      final res = await http.get(
        Uri.parse('$cartBaseUrl/carts/user/${widget.userId}'),
      );

      if (res.statusCode != 200) {
        throw Exception('Gagal ambil cart');
      }

      final data = jsonDecode(res.body);

      if (data['items'] != null) {
        for (var item in data['items']) {
          try {
            final productRes = await http.get(
              Uri.parse('$productBaseUrl/products/${item['product_id']}'),
            );

            if (productRes.statusCode == 200) {
              final product = jsonDecode(productRes.body);
              item['product_name'] = product['name'];
            } else {
              item['product_name'] = 'Produk';
            }
          } catch (_) {
            item['product_name'] = 'Produk';
          }
        }
      }

      setState(() {
        cartData = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        cartData = {'items': []};
        loading = false;
      });
    }
  }

  Future<void> deleteItem(int itemId) async {
    await http.delete(
      Uri.parse('$cartBaseUrl/cart_items/$itemId'),
    );
    fetchCart();
  }

  int getTotalPrice() {
    if (cartData == null || cartData!['items'] == null) return 0;

    int total = 0;

    for (var item in cartData!['items']) {
      final double price =
          double.tryParse(item['price']?.toString() ?? '0') ?? 0;
      final int qty = item['quantity'] ?? 0;

      total += price.toInt() * qty;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List items = cartData?['items'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keranjang',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: items.isEmpty
          ? const Center(child: Text('Keranjang kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];

                      final String productName =
                          item['product_name'] ?? 'Produk';
                      final int qty = item['quantity'] ?? 0;
                      final int price = (double.tryParse(
                                  item['price']?.toString() ?? '0') ??
                              0)
                          .toInt();

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            productName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text('Qty: $qty • Rp $price'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteItem(item['id']),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontSize: 18),
                      ),
                      Text(
                        'Rp ${getTotalPrice()}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
    );
  }
}
