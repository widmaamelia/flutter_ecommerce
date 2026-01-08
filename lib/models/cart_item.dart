class CartItem {
  final String productId;
  final String name;
  final int price;
  final int quantity;
  final int subtotal;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['product_id'].toString(),
      name: json['name'],
      price: json['price'] is int
          ? json['price']
          : int.parse(json['price'].toString()),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.parse(json['quantity'].toString()),
      subtotal: json['subtotal'] is int
          ? json['subtotal']
          : int.parse(json['subtotal'].toString()),
    );
  }
}
