import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../models/order.dart';

part 'order_repository.g.dart';

class OrderRepository {
  final Dio _dio;

  OrderRepository(this._dio);

  Future<List<Order>> getMyOrders() async {
    final response = await _dio.get('/client/orders');
    final data = response.data as List;
    return data.map((json) => Order.fromJson(json)).toList();
  }

  Future<List<Order>> getAllOrdersFranchisee() async {
    final response = await _dio.get('/franchisee/orders');
    final data = response.data as List;
    return data.map((json) => Order.fromJson(json)).toList();
  }

  Future<List<Order>> getProductionQueue() async {
    final response = await _dio.get('/production/orders');
    final data = response.data as List;
    return data.map((json) => Order.fromJson(json)).toList();
  }

  Future<Order> createOrder(
    String productId,
    int pointsToUse, {
    DateTime? readyDate,
    String? selectedSize,
  }) async {
    final body = <String, dynamic>{
      'product_id': productId,
      'use_loyalty_points': pointsToUse,
    };
    if (readyDate != null) {
      body['ready_date'] = readyDate.toUtc().toIso8601String();
    }
    if (selectedSize != null) {
      body['selected_size'] = selectedSize;
    }
    final response = await _dio.post('/client/orders', data: body);
    return Order.fromJson(response.data);
  }

  Future<List<Order>> createBatchOrders(
    List<Map<String, dynamic>> items,
    int pointsToUseTotal,
  ) async {
    final body = {
      'items': items,
      'use_loyalty_points_total': pointsToUseTotal,
    };
    final response = await _dio.post('/client/orders/batch', data: body);
    final data = response.data as List;
    return data.map((json) => Order.fromJson(json)).toList();
  }

  Future<Order> updateOrderStatus(
    String orderId,
    String newStatus,
    bool isProduction,
  ) async {
    final endpoint = isProduction
        ? '/production/orders/$orderId/status'
        : '/franchisee/orders/$orderId/status';
    final response = await _dio.patch(endpoint, data: {'status': newStatus});
    return Order.fromJson(response.data);
  }

  Future<Order> updateOrderUrgency(
    String orderId,
    bool isUrgent,
  ) async {
    final response = await _dio.patch(
      '/franchisee/orders/$orderId/urgent',
      data: {'is_urgent': isUrgent},
    );
    return Order.fromJson(response.data);
  }

  Future<int> getLoyaltyPoints() async {
    final response = await _dio.get('/client/profile');
    return (response.data['loyalty_points'] as num?)?.toInt() ?? 0;
  }
}

@riverpod
OrderRepository orderRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return OrderRepository(dio);
}

@riverpod
Future<List<Order>> myOrders(Ref ref) async {
  return ref.watch(orderRepositoryProvider).getMyOrders();
}

@riverpod
Future<int> loyaltyPoints(Ref ref) async {
  return ref.watch(orderRepositoryProvider).getLoyaltyPoints();
}
