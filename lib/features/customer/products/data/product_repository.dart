import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ApiClient apiClient =
      ApiClient(baseUrl: 'http://localhost:7777'); // Web uses localhost, emulator uses 10.0.2.2

  Future<List<ProductModel>> fetchProducts() async {
    try {
      final res = await apiClient.dio.get('/api/products');

      // Handle if API returns { "products": [...] } or directly a list
      final data = res.data is Map<String, dynamic> && res.data['products'] != null
          ? res.data['products']
          : res.data;

      if (data is! List) throw Exception('Unexpected response format: $data');

      return data.map<ProductModel>((json) => ProductModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }
}
