class DashboardMetrics {
  final double revenueToday;
  final int ordersToday;
  final int ordersCompletedToday;
  final double conversionRate;
  final double planCompletion;
  final int ordersCreated;
  final int ordersAccepted;
  final int ordersInProduction;

  DashboardMetrics({
    required this.revenueToday,
    required this.ordersToday,
    required this.ordersCompletedToday,
    required this.conversionRate,
    required this.planCompletion,
    required this.ordersCreated,
    required this.ordersAccepted,
    required this.ordersInProduction,
  });

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      revenueToday: (json['revenue_today'] as num).toDouble(),
      ordersToday: json['orders_today'] as int,
      ordersCompletedToday: json['orders_completed_today'] as int,
      conversionRate: (json['conversion_rate'] as num).toDouble(),
      planCompletion: (json['plan_completion'] as num).toDouble(),
      ordersCreated: json['orders_created'] as int,
      ordersAccepted: json['orders_accepted'] as int,
      ordersInProduction: json['orders_in_production'] as int,
    );
  }
}
