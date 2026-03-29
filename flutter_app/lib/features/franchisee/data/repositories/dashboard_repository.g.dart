
part of 'dashboard_repository.dart';



@ProviderFor(dashboardRepository)
final dashboardRepositoryProvider = DashboardRepositoryProvider._();

final class DashboardRepositoryProvider extends $FunctionalProvider<
    DashboardRepository,
    DashboardRepository,
    DashboardRepository> with $Provider<DashboardRepository> {
  DashboardRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'dashboardRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardRepositoryHash();

  @$internal
  @override
  $ProviderElement<DashboardRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DashboardRepository create(Ref ref) {
    return dashboardRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DashboardRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DashboardRepository>(value),
    );
  }
}

String _$dashboardRepositoryHash() =>
    r'cda97c812cafc9d428cb777a6952bcca29421219';

@ProviderFor(franchiseeMetrics)
final franchiseeMetricsProvider = FranchiseeMetricsFamily._();

final class FranchiseeMetricsProvider extends $FunctionalProvider<
        AsyncValue<DashboardMetrics>,
        DashboardMetrics,
        FutureOr<DashboardMetrics>>
    with $FutureModifier<DashboardMetrics>, $FutureProvider<DashboardMetrics> {
  FranchiseeMetricsProvider._(
      {required FranchiseeMetricsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'franchiseeMetricsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$franchiseeMetricsHash();

  @override
  String toString() {
    return r'franchiseeMetricsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DashboardMetrics> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardMetrics> create(Ref ref) {
    final argument = this.argument as String;
    return franchiseeMetrics(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FranchiseeMetricsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$franchiseeMetricsHash() => r'84181150322718eeaa5ae57f5e6bd80929993d06';

final class FranchiseeMetricsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DashboardMetrics>, String> {
  FranchiseeMetricsFamily._()
      : super(
          retry: null,
          name: r'franchiseeMetricsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  FranchiseeMetricsProvider call(
    String timeframe,
  ) =>
      FranchiseeMetricsProvider._(argument: timeframe, from: this);

  @override
  String toString() => r'franchiseeMetricsProvider';
}
