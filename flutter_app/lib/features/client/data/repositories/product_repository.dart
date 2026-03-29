import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../models/product.dart';

part 'product_repository.g.dart';

class ProductRepository {
  final Dio _dio;

  ProductRepository(this._dio);

  Future<List<Product>> getProducts() async {
    final response = await _dio.get('/client/products');
    final data = response.data as List;
    return data.map((json) => Product.fromJson(json)).toList();
  }
}

@riverpod
ProductRepository productRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ProductRepository(dio);
}

@riverpod
Future<List<Product>> products(Ref ref) async {
  return ref.watch(productRepositoryProvider).getProducts();
}
