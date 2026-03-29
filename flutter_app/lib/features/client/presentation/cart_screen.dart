import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/realtime_orders_provider.dart';

/// Full cart logic with Checkout API calls.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _isCheckingOut = false;
  int _pointsToUse = 0;

  Future<void> _checkout(List<CartItem> items) async {
    HapticFeedback.lightImpact();
    setState(() => _isCheckingOut = true);
    try {
      final repo = ref.read(orderRepositoryProvider);
      
      final mappedItems = items.map((item) {
        final map = <String, dynamic>{
          'product_id': item.product.id,
          'use_loyalty_points': 0,
        };
        if (item.readyDate != null) map['ready_date'] = item.readyDate!.toUtc().toIso8601String();
        if (item.size != null) map['selected_size'] = item.size;
        return map;
      }).toList();

      await repo.createBatchOrders(mappedItems, _pointsToUse);

      if (mounted) {
        ref.read(cartProvider.notifier).clear();
        ref.invalidate(loyaltyPointsProvider);
        ref.invalidate(myOrdersRealtimeProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ЗАКАЗ УСПЕШНО ОФОРМЛЕН',
              style: GoogleFonts.inter(letterSpacing: 2),
            ),
            backgroundColor: AppTheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/client');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCheckingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ОШИБКА: Попробуйте позже ($e)',
              style: GoogleFonts.inter(letterSpacing: 1),
            ),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartProvider.notifier).totalPrice;
    final loyaltyAsync = ref.watch(loyaltyPointsProvider);
    final availablePoints = loyaltyAsync.value ?? 0;

    final maxPoints = (totalPrice < availablePoints ? totalPrice : availablePoints).toInt();
    if (_pointsToUse > maxPoints) {
      _pointsToUse = maxPoints;
    }
    
    final finalPrice = totalPrice - _pointsToUse;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/client'),
        ),
        title: Text(
          'КОРЗИНА',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ),
      body: cartItems.isEmpty
          ? _buildEmptyCart()
          : _buildCartList(cartItems, totalPrice, finalPrice, availablePoints, maxPoints),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            color: AppTheme.surfaceContainer,
            child: const Center(
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 36,
                color: AppTheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'КОРЗИНА ПУСТА',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Добавьте товары из каталога',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.outline,
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: 200,
            child: OutlinedButton(
              onPressed: () => context.go('/client'),
              child: const Text('В КАТАЛОГ'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList(
    List<CartItem> items,
    double totalPrice,
    double finalPrice,
    int availablePoints,
    int maxPoints,
  ) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                padding: const EdgeInsets.all(16),
                color: AppTheme.surfaceContainerLowest,
                child: Row(
                  children: [
                    if (item.product.imageUrl != null)
                      Container(
                        width: 60,
                        height: 80,
                        color: AppTheme.outlineVariant,
                        child: Image.network(
                          item.product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                        ),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name.toUpperCase(),
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          if (item.size != null)
                            Text(
                              'РАЗМЕР: ${item.size}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppTheme.outline,
                              ),
                            ),
                          if (item.product.isPreorder) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              color: AppTheme.primary,
                              child: Text(
                                'ПРЕДЗАКАЗ',
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.onPrimary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            '${item.product.price.toStringAsFixed(0)} ₸',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.outline),
                      onPressed: () => ref.read(cartProvider.notifier).removeItem(index),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          decoration: const BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            border: Border(top: BorderSide(color: AppTheme.outlineVariant)),
          ),
          child: Column(
            children: [
              if (availablePoints > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'СПИСАТЬ БАЛЛЫ (ваши: $availablePoints)',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '-$_pointsToUse ₸',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _pointsToUse.toDouble(),
                  min: 0,
                  max: maxPoints > 0 ? maxPoints.toDouble() : 1.0,
                  activeColor: AppTheme.primary,
                  inactiveColor: AppTheme.outlineVariant,
                  divisions: maxPoints > 0 ? maxPoints : 1,
                  onChanged: maxPoints > 0
                      ? (val) => setState(() => _pointsToUse = val.toInt())
                      : null,
                ),
                const SizedBox(height: 8),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ИТОГО К ОПЛАТЕ',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    '${finalPrice.toStringAsFixed(0)} ₸',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isCheckingOut ? null : () => _checkout(items),
                  child: _isCheckingOut
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppTheme.onPrimary,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'ОПЛАТИТЬ ЗАКАЗ',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
