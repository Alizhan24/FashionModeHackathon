
part of 'realtime_orders_provider.dart';



@ProviderFor(myOrdersRealtime)
final myOrdersRealtimeProvider = MyOrdersRealtimeProvider._();

final class MyOrdersRealtimeProvider extends $FunctionalProvider<
        AsyncValue<List<Order>>, List<Order>, Stream<List<Order>>>
    with $FutureModifier<List<Order>>, $StreamProvider<List<Order>> {
  MyOrdersRealtimeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'myOrdersRealtimeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$myOrdersRealtimeHash();

  @$internal
  @override
  $StreamProviderElement<List<Order>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Order>> create(Ref ref) {
    return myOrdersRealtime(ref);
  }
}

String _$myOrdersRealtimeHash() => r'7338f7ff56513f0129df73506292a41156685dd4';

@ProviderFor(franchiseeOrdersRealtime)
final franchiseeOrdersRealtimeProvider = FranchiseeOrdersRealtimeProvider._();

final class FranchiseeOrdersRealtimeProvider extends $FunctionalProvider<
        AsyncValue<List<Order>>, List<Order>, Stream<List<Order>>>
    with $FutureModifier<List<Order>>, $StreamProvider<List<Order>> {
  FranchiseeOrdersRealtimeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'franchiseeOrdersRealtimeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$franchiseeOrdersRealtimeHash();

  @$internal
  @override
  $StreamProviderElement<List<Order>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Order>> create(Ref ref) {
    return franchiseeOrdersRealtime(ref);
  }
}

String _$franchiseeOrdersRealtimeHash() =>
    r'8ea46bcc5ca51029c9c411b3b4eb0d6a442b36ba';

@ProviderFor(productionOrdersRealtime)
final productionOrdersRealtimeProvider = ProductionOrdersRealtimeProvider._();

final class ProductionOrdersRealtimeProvider extends $FunctionalProvider<
        AsyncValue<List<Order>>, List<Order>, Stream<List<Order>>>
    with $FutureModifier<List<Order>>, $StreamProvider<List<Order>> {
  ProductionOrdersRealtimeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'productionOrdersRealtimeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$productionOrdersRealtimeHash();

  @$internal
  @override
  $StreamProviderElement<List<Order>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Order>> create(Ref ref) {
    return productionOrdersRealtime(ref);
  }
}

String _$productionOrdersRealtimeHash() =>
    r'783b29fcc78f866170b45dcdcd6e1b11f00ecbae';
