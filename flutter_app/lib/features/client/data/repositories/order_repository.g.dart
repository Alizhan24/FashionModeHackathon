
part of 'order_repository.dart';



@ProviderFor(orderRepository)
final orderRepositoryProvider = OrderRepositoryProvider._();

final class OrderRepositoryProvider extends $FunctionalProvider<OrderRepository,
    OrderRepository, OrderRepository> with $Provider<OrderRepository> {
  OrderRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'orderRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$orderRepositoryHash();

  @$internal
  @override
  $ProviderElement<OrderRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OrderRepository create(Ref ref) {
    return orderRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OrderRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OrderRepository>(value),
    );
  }
}

String _$orderRepositoryHash() => r'd9ee4ff0526331a5a639e3f4f05c8626c5823fc7';

@ProviderFor(myOrders)
final myOrdersProvider = MyOrdersProvider._();

final class MyOrdersProvider extends $FunctionalProvider<
        AsyncValue<List<Order>>, List<Order>, FutureOr<List<Order>>>
    with $FutureModifier<List<Order>>, $FutureProvider<List<Order>> {
  MyOrdersProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'myOrdersProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$myOrdersHash();

  @$internal
  @override
  $FutureProviderElement<List<Order>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Order>> create(Ref ref) {
    return myOrders(ref);
  }
}

String _$myOrdersHash() => r'cf2cf83b30396387e96461597ab104dd5627f4a4';

@ProviderFor(loyaltyPoints)
final loyaltyPointsProvider = LoyaltyPointsProvider._();

final class LoyaltyPointsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  LoyaltyPointsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'loyaltyPointsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$loyaltyPointsHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return loyaltyPoints(ref);
  }
}

String _$loyaltyPointsHash() => r'ce25c690b39e715915917dcd0fb8402c07069aca';
