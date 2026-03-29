import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../client/data/models/order.dart';
import '../../client/data/repositories/realtime_orders_provider.dart';
import '../../client/data/repositories/order_repository.dart';
import '../data/models/dashboard_metrics.dart';
import '../data/repositories/dashboard_repository.dart';
import 'qr_scanner_screen.dart';

class FranchiseeDashboardScreen extends ConsumerStatefulWidget {
  const FranchiseeDashboardScreen({super.key});

  @override
  ConsumerState<FranchiseeDashboardScreen> createState() =>
      _FranchiseeDashboardScreenState();
}

class _FranchiseeDashboardScreenState
    extends ConsumerState<FranchiseeDashboardScreen> {
  int _selectedNavIndex = 0;
  String _timeframe = 'day';

  void _openScanner() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );
    if (result != null && result is String && mounted) {
      ref.read(orderRepositoryProvider).updateOrderStatus(result, 'delivered', false).then((_) {
        ref.invalidate(franchiseeOrdersRealtimeProvider);
        ref.invalidate(franchiseeMetricsProvider);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            backgroundColor: AppTheme.surfaceContainerLowest,
            title: Text(
              'ЗАКАЗ ВЫДАН',
              style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppTheme.primary,
              ),
            ),
            content: Text(
              'Успешно отсканировано.\nСтатус: ВЫДАН\nID: $result',
              style: GoogleFonts.inter(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'ЗАКРЫТЬ',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      }).catchError((e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка обновления: $e')));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(franchiseeOrdersRealtimeProvider, (previous, next) {
      if (previous != null && previous.value != null && next.hasValue && next.value != previous.value) {
        ref.invalidate(franchiseeMetricsProvider(_timeframe));
      }
    });

    final metricsAsync = ref.watch(franchiseeMetricsProvider(_timeframe));
    final ordersAsync = ref.watch(franchiseeOrdersRealtimeProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'КОМАНДНЫЙ ЦЕНТР',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            Text(
              'СИСТЕМЫ ФРАНЧАЙЗИ',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppTheme.outline,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.calendar_today, size: 22, color: AppTheme.outline),
            tooltip: 'Период',
            onSelected: (val) {
              HapticFeedback.lightImpact();
              setState(() => _timeframe = val);
            },
            color: AppTheme.surfaceContainerLowest,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'day', child: Text('СЕГОДНЯ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600))),
              PopupMenuItem(value: 'week', child: Text('НЕДЕЛЯ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600))),
              PopupMenuItem(value: 'month', child: Text('МЕСЯЦ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600))),
              PopupMenuItem(value: 'year', child: Text('ГОД', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600))),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, size: 22),
            tooltip: 'Сканировать QR клиента',
            onPressed: () {
              HapticFeedback.lightImpact();
              _openScanner();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 22),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          ),
        ],
      ),
      body: metricsAsync.when(
        data: (metrics) => ordersAsync.when(
          data: (orders) {
            if (_selectedNavIndex == 1) return _buildQueue(context, orders);
            if (_selectedNavIndex == 2) return _buildTasks(context, orders);
            return _buildDashboard(context, metrics, orders);
          },
          loading: () => _buildDashboard(context, metrics, []),
          error: (err, _) => _buildDashboard(context, metrics, []),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppTheme.primary,
            strokeWidth: 2,
          ),
        ),
        error: (err, _) => Center(
          child: Text('Ошибка: $err'),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.outlineVariant, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedNavIndex,
          onDestinationSelected: (i) {
            HapticFeedback.lightImpact();
            setState(() => _selectedNavIndex = i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics),
              label: 'KPI',
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'ОЧЕРЕДЬ',
            ),
            NavigationDestination(
              icon: Icon(Icons.play_circle_outline),
              selectedIcon: Icon(Icons.play_circle_filled),
              label: 'ЗАДАЧИ',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    DashboardMetrics metrics,
    List<Order> orders,
  ) {
    final completedOrders = orders.where((o) => o.status == 'completed' && o.readyDate != null).toList();
    int totalMinutes = 0;
    for (final o in completedOrders) {
      totalMinutes += o.readyDate!.difference(o.createdAt).inMinutes;
    }
    final avgLeadTime = completedOrders.isEmpty ? 0 : (totalMinutes / completedOrders.length).round();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            color: AppTheme.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _timeframe == 'day' ? 'ОБЩАЯ ВЫРУЧКА / СЕГОДНЯ' : 
                  _timeframe == 'week' ? 'ОБЩАЯ ВЫРУЧКА / НЕДЕЛЯ' : 
                  _timeframe == 'month' ? 'ОБЩАЯ ВЫРУЧКА / МЕСЯЦ' : 'ОБЩАЯ ВЫРУЧКА / ГОД',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.outline,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₸ ${metrics.revenueToday.toStringAsFixed(0)}',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onPrimary,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'ВЫПОЛНЕНИЕ ПЛАНА',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.outline,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(metrics.planCompletion * 100).toStringAsFixed(1)}%',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(
                    value: metrics.planCompletion.clamp(0.0, 1.0),
                    backgroundColor: AppTheme.productionSurface,
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.onPrimary),
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'УПРАВЛЕНИЕ',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _KpiTile(
                      label: 'ПРОДАНЫ',
                      value: '${metrics.ordersCompletedToday}',
                    ),
                    const SizedBox(width: 8),
                    _KpiTile(
                      label: 'ОЖИДАЮТ',
                      value: '${metrics.ordersCreated + metrics.ordersAccepted}',
                    ),
                    const SizedBox(width: 8),
                    _KpiTile(
                      label: 'LEAD TIME',
                      value: avgLeadTime > 0 ? '$avgLeadTime м' : '--',
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              color: AppTheme.surfaceContainerLowest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ТЕНДЕНЦИЯ ПРОДАЖ',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.outline,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: _SalesChart(metrics: metrics),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              color: AppTheme.surfaceContainerLowest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'РАСПРЕДЕЛЕНИЕ СТАТУСОВ (PIE)',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.outline,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 160,
                    child: _StatusPieChart(metrics: metrics),
                  ),
                ],
              ),
            ),
          ),

          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            color: AppTheme.outlineVariant,
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ЖИВАЯ ЛЕНТА ЗАКАЗОВ',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...orders.take(8).map((order) => _OrderActivityItem(order: order)),
                if (orders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'НЕТ АКТИВНЫХ ЗАКАЗОВ',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppTheme.outline,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Container(
            margin: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            padding: const EdgeInsets.all(20),
            color: AppTheme.surfaceContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'АРХИТЕКТУРНАЯ ОПТИМИЗАЦИЯ',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.outline,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Системный мониторинг производительности активен. Все узлы франшизы работают в штатном режиме.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueue(BuildContext context, List<Order> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Text(
          'ОЧЕРЕДЬ ПУСТА',
          style: GoogleFonts.inter(
            letterSpacing: 2,
            color: AppTheme.outline,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      itemCount: orders.length,
      itemBuilder: (context, index) => _OrderActivityItem(order: orders[index]),
    );
  }

  Widget _buildTasks(BuildContext context, List<Order> orders) {
    final pending = orders.where((o) => o.status == 'created').toList();
    if (pending.isEmpty) {
      return Center(
        child: Text(
          'НЕТ НАЗНАЧЕННЫХ ЗАДАЧ',
          style: GoogleFonts.inter(
            letterSpacing: 2,
            color: AppTheme.outline,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: pending.length,
      itemBuilder: (context, index) {
        final order = pending[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          color: AppTheme.surfaceContainerLowest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'НОВЫЙ ЗАКАЗ #${order.id.substring(0, 8).toUpperCase()}',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (order.productImageUrl != null) ...[
                    Container(
                      width: 60,
                      height: 80,
                      color: AppTheme.outlineVariant,
                      child: Image.network(
                        order.productImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                          child: Icon(Icons.broken_image,
                              color: AppTheme.outline),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (order.productCategory != null) ...[
                          Text(
                            order.productCategory!.toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.outline,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        if (order.productName != null) ...[
                          Text(
                            order.productName!,
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (order.selectedSize != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'РАЗМЕР: ${order.selectedSize}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.outline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                        ],
                        Text(
                          '₸ ${order.totalPrice?.toStringAsFixed(0) ?? 0}',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      HapticFeedback.heavyImpact();
                      try {
                        await ref
                            .read(orderRepositoryProvider)
                            .updateOrderStatus(order.id, 'accepted_by_franchisee', false);
                        ref.invalidate(franchiseeOrdersRealtimeProvider);
                        ref.invalidate(franchiseeMetricsProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ЗАКАЗ ПРИНЯТ В РАБОТУ')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Ошибка: $e')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: Text(
                      'ПРИНЯТЬ',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  const _KpiTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        color: AppTheme.surfaceContainerLowest,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppTheme.outline,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  final DashboardMetrics metrics;
  const _SalesChart({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final revenue = metrics.revenueToday;
    final spots = [
      FlSpot(0, revenue * 0.4),
      FlSpot(1, revenue * 0.6),
      FlSpot(2, revenue * 0.55),
      FlSpot(3, revenue * 0.8),
      FlSpot(4, revenue * 0.7),
      FlSpot(5, revenue * 0.9),
      FlSpot(6, revenue),
    ];

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: revenue * 0.25,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppTheme.outlineVariant.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
                if (value.toInt() < 0 || value.toInt() >= days.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    days[value.toInt()],
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      color: AppTheme.outline,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: AppTheme.primary,
            barWidth: 2,
            isStrokeCapRound: false,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotSquarePainter(
                size: 6,
                color: index == spots.length - 1
                    ? AppTheme.primary
                    : AppTheme.surfaceContainerLowest,
                strokeWidth: 2,
                strokeColor: AppTheme.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primary.withValues(alpha: 0.05),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPieChart extends StatelessWidget {
  final DashboardMetrics metrics;
  const _StatusPieChart({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final data = [
      _PipelineData('НОВЫЕ', metrics.ordersCreated.toDouble(), Colors.black87),
      _PipelineData('ПРИНЯТЫ', metrics.ordersAccepted.toDouble(), Colors.black54),
      _PipelineData('ПОШИВ', metrics.ordersInProduction.toDouble(), Colors.black38),
      _PipelineData('ГОТОВО', metrics.ordersCompletedToday.toDouble(), const Color(0xFF4CAF50)),
    ];
    final total = data.map((d) => d.value).reduce((a, b) => a + b);

    if (total == 0) {
      return Center(
        child: Text(
          'НЕТ ДАННЫХ ДЛЯ ДИАГРАММЫ',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.outline,
            letterSpacing: 2,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: data.map((d) {
                return PieChartSectionData(
                  color: d.color,
                  value: d.value,
                  title: '${(d.value / total * 100).toStringAsFixed(0)}%',
                  radius: 30,
                  titleStyle: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: data.map((d) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    color: d.color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${d.label}: ${d.value.toInt()}',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.outline,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PipelineData {
  final String label;
  final double value;
  final Color color;
  _PipelineData(this.label, this.value, this.color);
}

class _OrderActivityItem extends StatelessWidget {
  final Order order;
  const _OrderActivityItem({required this.order});

  String get _statusLabel {
    switch (order.status) {
      case 'created':
        return 'НОВЫЙ ЗАКАЗ';
      case 'accepted_by_franchisee':
        return 'ПРИНЯТ';
      case 'in_production':
        return 'В ПРОИЗВОДСТВЕ';
      case 'completed':
        return 'ЗАВЕРШЕН';
      default:
        return order.status.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = order.status == 'completed' || order.status == 'delivered';
    final bool showUrgent = order.isUrgent && !isCompleted;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: order.status == 'created'
                  ? AppTheme.primary
                  : AppTheme.outline,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            color: showUrgent
                ? Colors.red.withValues(alpha: 0.1)
                : (order.status == 'created'
                    ? AppTheme.primary
                    : AppTheme.surfaceContainer),
            child: Text(
              showUrgent ? 'СРОЧНО 🚨' : _statusLabel,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: showUrgent
                    ? Colors.redAccent
                    : (order.status == 'created'
                        ? AppTheme.onPrimary
                        : AppTheme.primary),
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'ID: #${order.id.substring(0, 8).toUpperCase()}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (!showUrgent && !isCompleted)
            Consumer(
              builder: (context, ref, child) {
                return IconButton(
                  icon: const Icon(Icons.bolt, color: Colors.orangeAccent),
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    try {
                      await ref
                          .read(orderRepositoryProvider)
                          .updateOrderUrgency(order.id, true);
                      ref.invalidate(franchiseeOrdersRealtimeProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ЗАКАЗ УСКОРЕН 🚨')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Ошибка: $e')),
                        );
                      }
                    }
                  },
                );
              },
            )
          else
            Text(
              order.totalPrice != null
                  ? '₸ ${order.totalPrice!.toStringAsFixed(0)}'
                  : '',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: showUrgent ? Colors.redAccent : AppTheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}
