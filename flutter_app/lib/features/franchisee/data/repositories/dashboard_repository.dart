import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../models/dashboard_metrics.dart';

part 'dashboard_repository.g.dart';

class DashboardRepository {
  final Dio _dio;

  DashboardRepository(this._dio);

  Future<DashboardMetrics> getMetrics(String timeframe) async {
    final response = await _dio.get('/franchisee/dashboard/metrics', queryParameters: {'timeframe': timeframe});
    return DashboardMetrics.fromJson(response.data);
  }
}

@riverpod
DashboardRepository dashboardRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return DashboardRepository(dio);
}

@riverpod
Future<DashboardMetrics> franchiseeMetrics(Ref ref, String timeframe) async {
  return ref.watch(dashboardRepositoryProvider).getMetrics(timeframe);
}
