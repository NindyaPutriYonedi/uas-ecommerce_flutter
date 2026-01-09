class CartItem {
  final int id;
  final int productId;
  final int quantity;
  final double price;
  final String? productName; // 🔥 boleh null

  CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.price,
    this.productName,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: (json['price'] != null)
          ? double.tryParse(json['price'].toString()) ?? 0.0
          : 0.0,
      productName: json['product_name'], // boleh null
    );
  }
}
