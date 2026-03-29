import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../client/data/models/order.dart';
import '../../client/data/repositories/order_repository.dart';
import '../../client/data/repositories/realtime_orders_provider.dart';

class ProductionTabletScreen extends ConsumerStatefulWidget {
  const ProductionTabletScreen({super.key});

  @override
  ConsumerState<ProductionTabletScreen> createState() =>
      _ProductionTabletScreenState();
}

class _ProductionTabletScreenState
    extends ConsumerState<ProductionTabletScreen> {
  int _selectedNavIndex = 1; // Default to QUEUE tab

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(productionOrdersRealtimeProvider);

    return Theme(
      data: AppTheme.productionTheme,
      child: Scaffold(
        backgroundColor: AppTheme.productionBg,
        appBar: AppBar(
          backgroundColor: AppTheme.productionBg,
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 10),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4CAF50),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ПРОИЗВОДСТВО',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.productionAccent,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'ПРОИЗВОДСТВЕННЫЙ ЦЕХ',
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.outline,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.logout,
                color: AppTheme.productionAccent,
                size: 22,
              ),
              onPressed: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ),
        body: ordersAsync.when(
          data: (orders) => _buildBodyForTab(orders),
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: AppTheme.productionAccent,
              strokeWidth: 2,
            ),
          ),
          error: (err, _) => Center(
            child: Text(
              'ОШИБКА: $err',
              style: const TextStyle(color: AppTheme.error, fontSize: 16),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppTheme.productionSurface, width: 1),
            ),
          ),
          child: Theme(
            data: ThemeData.dark().copyWith(
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: AppTheme.productionBg,
                elevation: 0,
                height: 64,
                indicatorColor: Colors.transparent,
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.productionAccent,
                      letterSpacing: 1.5,
                    );
                  }
                  return GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.outline,
                    letterSpacing: 1,
                  );
                }),
                iconTheme: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const IconThemeData(
                      color: AppTheme.productionAccent,
                      size: 22,
                    );
                  }
                  return const IconThemeData(
                    color: AppTheme.outline,
                    size: 22,
                  );
                }),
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
                  label: 'СВОДКА',
                ),
                NavigationDestination(
                  icon: Icon(Icons.list_alt_outlined),
                  selectedIcon: Icon(Icons.list_alt),
                  label: 'ОЧЕРЕДЬ',
                ),
                NavigationDestination(
                  icon: Icon(Icons.play_circle_outline),
                  selectedIcon: Icon(Icons.play_circle_filled),
                  label: 'В РАБОТЕ',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Route body content based on selected nav tab.
  Widget _buildBodyForTab(List<Order> orders) {
    switch (_selectedNavIndex) {
      case 0:
        return _buildKpiView(orders);
      case 2:
        return _buildFilteredList(
          orders.where((o) => o.status == 'in_production').toList(),
          emptyLabel: 'НЕТ ЗАКАЗОВ В РАБОТЕ',
        );
      case 1:
      default:
        return _buildFilteredList(
          orders.where((o) => o.status == 'accepted_by_franchisee').toList(),
          emptyLabel: 'ОЧЕРЕДЬ ПУСТА',
        );
    }
  }

  /// KPI summary view for the production team.
  Widget _buildKpiView(List<Order> orders) {
    final waiting = orders.where((o) => o.status == 'accepted_by_franchisee').length;
    final inProgress = orders.where((o) => o.status == 'in_production').length;
    final total = orders.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: AppTheme.productionSurface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ВСЕГО В ОЧЕРЕДИ',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.outline,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$total',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.productionAccent,
                    letterSpacing: -2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: AppTheme.productionSurface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFFC107),
                        ),
                      ),
                      Text(
                        '$waiting',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.productionAccent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ОЖИДАЮТ',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.outline,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: AppTheme.productionSurface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                      Text(
                        '$inProgress',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.productionAccent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'В ПРОЦЕССЕ',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.outline,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            color: AppTheme.productionSurface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'СТАТУС СИСТЕМЫ',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.outline,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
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
                      'Производственная линия активна',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTheme.productionAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Filtered order list with empty state handling.
  Widget _buildFilteredList(List<Order> filteredOrders, {required String emptyLabel}) {
    if (filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              color: AppTheme.productionSurface,
              child: const Center(
                child: Icon(
                  Icons.inbox_outlined,
                  color: AppTheme.outline,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              emptyLabel,
              style: GoogleFonts.spaceGrotesk(
                color: AppTheme.outline,
                fontWeight: FontWeight.w700,
                fontSize: 22,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Все заказы выполнены',
              style: GoogleFonts.inter(
                color: AppTheme.outline,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          color: AppTheme.productionSurface,
          child: Row(
            children: [
              _ProdStat(
                label: 'ПОКАЗАНО',
                value: '${filteredOrders.length}',
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: filteredOrders.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: 16),
            itemBuilder: (_, i) => _TaskCard(order: filteredOrders[i]),
          ),
        ),
      ],
    );
  }
}

class _ProdStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProdStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.productionAccent,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppTheme.outline,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

/// Production task card with stage indicators and large touch-friendly buttons.
class _TaskCard extends ConsumerStatefulWidget {
  final Order order;
  const _TaskCard({required this.order});

  @override
  ConsumerState<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<_TaskCard> with SingleTickerProviderStateMixin {
  bool _isProcessing = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String newStatus) async {
    HapticFeedback.heavyImpact();
    setState(() => _isProcessing = true);
    try {
      await ref
          .read(orderRepositoryProvider)
          .updateOrderStatus(widget.order.id, newStatus, true);
      ref.invalidate(productionOrdersRealtimeProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ОШИБКА: $e',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isWaiting = order.status == 'accepted_by_franchisee';

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final isUrgent = order.isUrgent;
        final pulseColor = isUrgent
            ? Color.lerp(AppTheme.productionSurface, Colors.red[900]!, _pulseController.value)
            : AppTheme.productionSurface;

        return Container(
          color: pulseColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: isUrgent
                          ? Colors.redAccent
                          : (isWaiting ? const Color(0xFFFFC107) : const Color(0xFF4CAF50)),
                      width: 4,
                    ),
                  ),
                ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${order.id.substring(0, 8).toUpperCase()}',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.productionAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  color: isUrgent
                      ? Colors.redAccent
                      : (isWaiting ? const Color(0xFFFFC107) : const Color(0xFF4CAF50)),
                  child: Text(
                    isUrgent ? 'СРОЧНО 🚨' : (isWaiting ? 'ОЖИДАНИЕ' : 'В РАБОТЕ'),
                    style: GoogleFonts.inter(
                      color: isUrgent ? Colors.white : AppTheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.productImageUrl != null) ...[
                      Container(
                        width: 100,
                        height: 120,
                        color: AppTheme.productionSurface,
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
                      const SizedBox(width: 20),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (order.productCategory != null) ...[
                            Text(
                              order.productCategory!.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.outline,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            order.productName?.toUpperCase() ?? 'ТОВАР',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                              color: AppTheme.productionAccent,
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
                                fontSize: 14,
                                color: AppTheme.outline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            '₸ ${order.totalPrice?.toStringAsFixed(0) ?? '—'}',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppTheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _ProductionStages(isInProduction: !isWaiting),
                const SizedBox(height: 20),

                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => _updateStatus(
                              isWaiting ? 'in_production' : 'completed',
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isWaiting
                          ? const Color(0xFFFFC107)
                          : const Color(0xFF4CAF50),
                      foregroundColor: AppTheme.primary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      textStyle: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        letterSpacing: 2,
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppTheme.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(isWaiting ? 'НАЧАТЬ ПОШИВ' : 'ЗАВЕРШИТЬ'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    },
   );
  }
}

/// Visual production stage indicator.
class _ProductionStages extends StatelessWidget {
  final bool isInProduction;
  const _ProductionStages({required this.isInProduction});

  @override
  Widget build(BuildContext context) {
    final stages = ['ЛЕКАЛО', 'ПОШИВ', 'ОТК', 'ГОТОВО'];
    final activeIndex = isInProduction ? 1 : 0;

    return Row(
      children: List.generate(stages.length, (i) {
        final isDone = i < activeIndex;
        final isCurrent = i == activeIndex;
        final isLast = i == stages.length - 1;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isDone || isCurrent
                            ? AppTheme.productionAccent
                            : Colors.transparent,
                        border: Border.all(
                          color: isDone || isCurrent
                              ? AppTheme.productionAccent
                              : AppTheme.outline,
                          width: 1,
                        ),
                      ),
                      child: isDone
                          ? const Icon(
                              Icons.check,
                              size: 12,
                              color: AppTheme.primary,
                            )
                          : isCurrent
                              ? Container(
                                  margin: const EdgeInsets.all(4),
                                  color: AppTheme.primary,
                                )
                              : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stages[i],
                      style: GoogleFonts.inter(
                        fontSize: 8,
                        fontWeight: isDone || isCurrent
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isDone || isCurrent
                            ? AppTheme.productionAccent
                            : AppTheme.outline,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 1,
                    margin: const EdgeInsets.only(bottom: 18),
                    color: isDone
                        ? AppTheme.productionAccent
                        : AppTheme.productionSurface,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
