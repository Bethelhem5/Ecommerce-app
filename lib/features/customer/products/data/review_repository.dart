import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final ApiClient apiClient;

  ReviewRepository(this.apiClient);
  Future<List<ReviewModel>> fetchReviews(String productId) async {
  final res = await apiClient.dio.get('/reviews/product/$productId');
  return (res.data['reviews'] as List)
      .map((e) => ReviewModel.fromJson(e))
      .toList();
}


}
