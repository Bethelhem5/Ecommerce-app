class SellerProductModel {
  final int id;
  final String name;
  final double price;
  final int stock;
  final String? image;

  SellerProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.image,
  });

  factory SellerProductModel.fromJson(Map<String, dynamic> json) {
    return SellerProductModel(
      id: json['id'],
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      stock: json['stock'] ?? 0,
      image: json['image'], // <-- IMPORTANT
    );
  }
}
