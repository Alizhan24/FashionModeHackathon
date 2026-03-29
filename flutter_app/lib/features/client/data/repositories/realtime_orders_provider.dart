import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';
import 'order_repository.dart';

part 'realtime_orders_provider.g.dart';

@riverpod
Stream<List<Order>> myOrdersRealtime(Ref ref) async* {
  final repo = ref.read(orderRepositoryProvider);
  final controller = StreamController<List<Order>>();
  
  try {
    controller.add(await repo.getMyOrders());
  } catch (e) {
    debugPrint('❌ [CLIENT RT] Initial fetch failed: $e');
  }

  final channel = Supabase.instance.client.channel('orders_client_rt');
  channel.onPostgresChanges(
    event: PostgresChangeEvent.all,
    schema: 'public',
    table: 'orders',
    callback: (payload) async {
      debugPrint('🔔 [CLIENT RT] Received event: ${payload.eventType} on ${payload.table}');
      try {
        controller.add(await repo.getMyOrders());
      } catch (e) {
        debugPrint('❌ [CLIENT RT] Refetch failed: $e');
      }
    },
  ).subscribe((status, [error]) {
    debugPrint('📡 [CLIENT RT] Channel status: $status ${error ?? ''}');
  });

  ref.onDispose(() {
    debugPrint('🧹 [CLIENT RT] Disposing channel');
    channel.unsubscribe();
    controller.close();
  });

  yield* controller.stream;
}

@riverpod
Stream<List<Order>> franchiseeOrdersRealtime(Ref ref) async* {
  final repo = ref.read(orderRepositoryProvider);
  final controller = StreamController<List<Order>>();
  
  try {
    controller.add(await repo.getAllOrdersFranchisee());
  } catch (e) {
    debugPrint('❌ [FRANCHISEE RT] Initial fetch failed: $e');
  }

  final channel = Supabase.instance.client.channel('orders_franchisee_rt');
  channel.onPostgresChanges(
    event: PostgresChangeEvent.all,
    schema: 'public',
    table: 'orders',
    callback: (payload) async {
      debugPrint('🔔 [FRANCHISEE RT] Received event: ${payload.eventType} on ${payload.table}');
      try {
        controller.add(await repo.getAllOrdersFranchisee());
      } catch (e) {
        debugPrint('❌ [FRANCHISEE RT] Refetch failed: $e');
      }
    },
  ).subscribe((status, [error]) {
    debugPrint('📡 [FRANCHISEE RT] Channel status: $status ${error ?? ''}');
  });

  ref.onDispose(() {
    debugPrint('🧹 [FRANCHISEE RT] Disposing channel');
    channel.unsubscribe();
    controller.close();
  });

  yield* controller.stream;
}

@riverpod
Stream<List<Order>> productionOrdersRealtime(Ref ref) async* {
  final repo = ref.read(orderRepositoryProvider);
  final controller = StreamController<List<Order>>();
  
  try {
    controller.add(await repo.getProductionQueue());
  } catch (e) {
    debugPrint('❌ [PRODUCTION RT] Initial fetch failed: $e');
  }

  final channel = Supabase.instance.client.channel('orders_production_rt');
  channel.onPostgresChanges(
    event: PostgresChangeEvent.all,
    schema: 'public',
    table: 'orders',
    callback: (payload) async {
      debugPrint('🔔 [PRODUCTION RT] Received event: ${payload.eventType} on ${payload.table}');
      try {
        controller.add(await repo.getProductionQueue());
      } catch (e) {
        debugPrint('❌ [PRODUCTION RT] Refetch failed: $e');
      }
    },
  ).subscribe((status, [error]) {
    debugPrint('📡 [PRODUCTION RT] Channel status: $status ${error ?? ''}');
  });

  ref.onDispose(() {
    debugPrint('🧹 [PRODUCTION RT] Disposing channel');
    channel.unsubscribe();
    controller.close();
  });

  yield* controller.stream;
}
