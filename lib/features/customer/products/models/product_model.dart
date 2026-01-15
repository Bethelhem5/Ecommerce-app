class ProductModel {
  final int id;
  final String name;
  final double price;
  final String image;
  final String description;
  final double avgRating;
  final int? categoryId; // <- optional if backend sends it

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.avgRating,
    required this.description,
    this.categoryId,
  });

 factory ProductModel.fromJson(Map<String, dynamic> json) {
  return ProductModel(
    id: int.parse(json['id'].toString()),
    name: json['name'].toString(),

    // FIXED PRICE
    price: double.tryParse(json['price'].toString()) ?? 0.0,

    image: json['image'].toString(),
    description: json['description'].toString(),

    // FIXED RATING
    avgRating: double.tryParse(json['avgRating']?.toString() ?? '0') ?? 0.0,

    // FIXED CATEGORY
    categoryId: json['categoryId'] != null
        ? int.tryParse(json['categoryId'].toString())
        : null,
  );
}

}
