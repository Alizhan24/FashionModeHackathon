import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../data/models/order.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/realtime_orders_provider.dart';

/// Works as a standalone route and also as an inline tab in ClientShowcaseScreen.
class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(myOrdersRealtimeProvider);
    final loyaltyAsync = ref.watch(loyaltyPointsProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/client'),
        ),
        title: Text(
          'МОИ ЗАКАЗЫ',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          loyaltyAsync.when(
            data: (pts) => _LoyaltyBar(points: pts),
            loading: () => const SizedBox(height: 80),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),

          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          color: AppTheme.surfaceContainer,
                          child: const Center(
                            child: Icon(
                              Icons.receipt_long_outlined,
                              size: 28,
                              color: AppTheme.outline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'ЗАКАЗОВ ПОКА НЕТ',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.outline,
                            fontSize: 18,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: orders.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 20),
                  itemBuilder: (_, i) => _OrderCard(order: orders[i]),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primary,
                  strokeWidth: 2,
                ),
              ),
              error: (err, _) => Center(child: Text('Ошибка: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal loyalty progress barstyle.
class _LoyaltyBar extends StatelessWidget {
  final int points;
  const _LoyaltyBar({required this.points});

  @override
  Widget build(BuildContext context) {
    const nextTier = 100;
    final progress = (points / nextTier).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ПРОГРАММА ЛОЯЛЬНОСТИ',
                style: GoogleFonts.inter(
                  letterSpacing: 2,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.outline,
                ),
              ),
              Text(
                '$points / $nextTier',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.primary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 4,
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.surfaceContainerHigh,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
              borderRadius: BorderRadius.zero,
            ),
          ),
        ],
      ),
    );
  }
}

/// Single order card with architectural timeline stepper.
class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  int get _activeStep {
    switch (order.status) {
      case 'created':
        return 0;
      case 'accepted_by_franchisee':
        return 1;
      case 'in_production':
        return 2;
      case 'completed':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  String get _statusLabel {
    switch (order.status) {
      case 'created':
        return 'ОФОРМЛЕН';
      case 'accepted_by_franchisee':
        return 'ПРИНЯТ';
      case 'in_production':
        return 'ПОШИВ';
      case 'completed':
        return 'ГОТОВ';
      case 'delivered':
        return 'ВЫДАН';
      default:
        return order.status.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['ОФОРМЛЕН', 'ПРИНЯТ', 'ПОШИВ', 'ГОТОВ', 'ВЫДАН'];

    return Container(
      color: AppTheme.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: AppTheme.primary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${order.id.substring(0, 8).toUpperCase()}',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.onPrimary,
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
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.onPrimary.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _statusLabel,
                    style: GoogleFonts.inter(
                      color: AppTheme.onPrimary,
                      fontWeight: FontWeight.w700,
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
                Text(
                  order.productName?.toUpperCase() ?? 'ТОВАР',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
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
                if (order.totalPrice != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${order.totalPrice!.toStringAsFixed(0)} ₸',
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                Row(
                  children: List.generate(steps.length, (i) {
                    final isCompleted = i <= _activeStep;
                    final isCurrent = i == _activeStep;
                    final isLast = i == steps.length - 1;
                    return Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? AppTheme.primary
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isCompleted
                                          ? AppTheme.primary
                                          : AppTheme.outlineVariant,
                                      width: isCurrent ? 2 : 1,
                                    ),
                                  ),
                                  child: isCompleted
                                      ? const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: AppTheme.onPrimary,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  steps[i],
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 8,
                                    fontWeight: isCompleted
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isCompleted
                                        ? AppTheme.primary
                                        : AppTheme.outline,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                height: 1,
                                margin: const EdgeInsets.only(bottom: 20),
                                color: (i < _activeStep)
                                    ? AppTheme.primary
                                    : AppTheme.outlineVariant,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
