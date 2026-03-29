import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/models/product.dart';
import '../data/models/order.dart';
import '../data/repositories/realtime_orders_provider.dart';
import '../providers/cart_provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:qr_flutter/qr_flutter.dart';

final categoryFilterProvider = NotifierProvider<CategoryFilter, String>(CategoryFilter.new);

class CategoryFilter extends Notifier<String> {
  @override
  String build() => 'ВСЕ';

  void setCategory(String category) {
    state = category;
  }
}

/// Now uses bottom navigation for Catalog / Orders / Profile.
class ClientShowcaseScreen extends ConsumerStatefulWidget {
  const ClientShowcaseScreen({super.key});

  @override
  ConsumerState<ClientShowcaseScreen> createState() =>
      _ClientShowcaseScreenState();
}

class _ClientShowcaseScreenState extends ConsumerState<ClientShowcaseScreen> {
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<Order>>>(
      myOrdersRealtimeProvider,
      (previous, next) {
        if (previous != null && previous.hasValue && next.hasValue) {
          final oldOrders = previous.value!;
          final newOrders = next.value!;
          for (final newOrder in newOrders) {
            final oldOrder = oldOrders.where((o) => o.id == newOrder.id).firstOrNull;
            if (oldOrder != null && oldOrder.status != newOrder.status) {
              String statusLabel = newOrder.status.toUpperCase();
              if (newOrder.status == 'accepted_by_franchisee') statusLabel = 'ПРИНЯТ ФРАНЧАЙЗИ';
              if (newOrder.status == 'in_production') statusLabel = 'В ПРОИЗВОДСТВЕ';
              if (newOrder.status == 'completed') statusLabel = 'ГОТОВ К ВЫДАЧЕ';

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'ЗАКАЗ ВИДОИЗМЕНЕН:\n$statusLabel',
                    style: GoogleFonts.inter(letterSpacing: 1),
                  ),
                  backgroundColor: AppTheme.primary,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          }
        }
      },
    );

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: _buildBody(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.outlineVariant, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedNavIndex,
          onDestinationSelected: (i) => setState(() => _selectedNavIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'КАТАЛОГ',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'ЗАКАЗЫ',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'ПРОФИЛЬ',
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedNavIndex == 0 ? Consumer(
        builder: (context, ref, child) {
          final cartItems = ref.watch(cartProvider);
          if (cartItems.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => context.go('/client/cart'),
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.onPrimary,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('${cartItems.length} ТОВАР(ОВ)', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
          );
        },
      ) : null,
    );
  }

  Widget _buildBody() {
    switch (_selectedNavIndex) {
      case 1:
        return _buildOrdersTab();
      case 2:
        return _buildProfileTab();
      default:
        return _buildCatalogTab();
    }
  }

  Widget _buildCatalogTab() {
    final productsAsync = ref.watch(productsProvider);
    final loyaltyAsync = ref.watch(loyaltyPointsProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);

    return productsAsync.when(
      data: (allProducts) {
        final products = selectedCategory == 'ВСЕ' 
            ? allProducts 
            : allProducts.where((p) => p.category?.toUpperCase() == selectedCategory).toList();

        return CustomScrollView(
          slivers: [
            _buildHeroBanner(loyaltyAsync),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'КАТАЛОГ',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['ВСЕ', 'ВЕРХ', 'НИЗ', 'АКСЕССУАРЫ'].map((cat) {
                          final isSelected = selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(
                                cat,
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? AppTheme.onPrimary : AppTheme.primary,
                                  letterSpacing: 2,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) => ref.read(categoryFilterProvider.notifier).setCategory(cat),
                              backgroundColor: Colors.transparent,
                              selectedColor: AppTheme.primary,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.outlineVariant),
                              ),
                              showCheckmark: false,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 1,
                      color: AppTheme.outlineVariant,
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = products[index];
                    return _ProductCard(product: product);
                  },
                  childCount: products.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                padding: const EdgeInsets.all(32),
                color: AppTheme.surfaceContainer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'АРХИВ',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Курируемая коллекция прошлых силуэтов и основных деталей, определяющих эстетику AVISHU. Вневременность, архитектурность, строгая монохромность.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => CustomScrollView(
        slivers: [
          _buildHeroBanner(loyaltyAsync),
          SliverToBoxAdapter(
            child: Shimmer.fromColors(
              baseColor: AppTheme.surfaceContainer,
              highlightColor: AppTheme.surfaceContainerHigh,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
                itemCount: 4,
                itemBuilder: (_, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: Container(color: Colors.white)),
                    const SizedBox(height: 10),
                    Container(height: 12, color: Colors.white),
                    const SizedBox(height: 4),
                    Container(height: 12, width: 40, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      error: (err, stackTrace) => Center(child: Text('Ошибка загрузки: $err')),
    );
  }

  Widget _buildHeroBanner(AsyncValue<int> loyaltyAsync) {
    return SliverToBoxAdapter(
      child: Container(
        height: 400,
        color: AppTheme.primary,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=800&q=80',
              fit: BoxFit.cover,
              color: Colors.black.withValues(alpha: 0.6),
              colorBlendMode: BlendMode.darken,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'НОВАЯ\nКОЛЛЕКЦИЯ',
                    style: TextStyle(
                      fontSize: 48,
                      height: 0.9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2,
                      color: AppTheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Исследование структурной формы\nи монохромной дисциплины.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.4,
                      color: AppTheme.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Осень/Зима 2026.',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                      color: AppTheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          loyaltyAsync.when(
                            data: (pts) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.onPrimary
                                      .withValues(alpha: 0.5),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.diamond_outlined,
                                    size: 14,
                                    color: AppTheme.onPrimary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$pts',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: AppTheme.onPrimary,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            loading: () => const SizedBox.shrink(),
                            error: (error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    final ordersAsync = ref.watch(myOrdersRealtimeProvider);
    final loyaltyAsync = ref.watch(loyaltyPointsProvider);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          color: AppTheme.surface,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.outlineVariant, width: 1),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'МОИ ЗАКАЗЫ',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),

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
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 20),
                itemBuilder: (_, i) => _OrderCard(order: orders[i]),
              );
            },
            loading: () => Shimmer.fromColors(
              baseColor: AppTheme.surfaceContainer,
              highlightColor: AppTheme.surfaceContainerHigh,
              child: ListView.separated(
                padding: const EdgeInsets.all(24),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (_, __) => Container(
                  height: 180,
                  color: Colors.white,
                ),
              ),
            ),
            error: (err, _) => Center(child: Text('Ошибка: $err')),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    final loyaltyAsync = ref.watch(loyaltyPointsProvider);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          color: AppTheme.surface,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.outlineVariant, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ПРОФИЛЬ',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, size: 22),
                  onPressed: () => Supabase.instance.client.auth.signOut(),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                loyaltyAsync.when(
                  data: (pts) {
                    const nextTier = 100;
                    final progress = (pts / nextTier).clamp(0.0, 1.0);
                    return Container(
                      padding: const EdgeInsets.all(24),
                      color: AppTheme.primary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.diamond_outlined,
                                size: 20,
                                color: AppTheme.onPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'ПРОГРАММА ЛОЯЛЬНОСТИ',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.outline,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '$pts',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.onPrimary,
                              letterSpacing: -1,
                            ),
                          ),
                          Text(
                            'БАЛЛОВ',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.outline,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 3,
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: AppTheme.productionSurface,
                              valueColor: const AlwaysStoppedAnimation(
                                  AppTheme.onPrimary),
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'До следующего уровня: ${nextTier - pts}',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppTheme.outline,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox(height: 120),
                  error: (error, stackTrace) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(20),
                  color: AppTheme.surfaceContainerLowest,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'АККАУНТ',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.outline,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        Supabase.instance.client.auth.currentUser?.email ?? '—',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => Supabase.instance.client.auth.signOut(),
                    child: Text(
                      'ВЫЙТИ ИЗ АККАУНТА',
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
      default:
        return order.status.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['ОФОРМЛЕН', 'ПРИНЯТ', 'ПОШИВ', 'ГОТОВ'];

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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.productImageUrl != null) ...[
                      Container(
                        width: 80,
                        height: 100,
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
                          Text(
                            order.productName?.toUpperCase() ?? 'ТОВАР',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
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
                        ],
                      ),
                    ),
                  ],
                ),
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
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOut,
                                  width: isCurrent ? 28 : 24,
                                  height: isCurrent ? 28 : 24,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? AppTheme.primary
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isCompleted || isCurrent
                                          ? AppTheme.primary
                                          : AppTheme.outlineVariant,
                                      width: isCurrent ? 2 : 1,
                                    ),
                                    boxShadow: isCurrent ? [
                                      BoxShadow(
                                        color: AppTheme.primary.withValues(alpha: 0.2),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ] : [],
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
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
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

                if (order.status == 'completed') ...[
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    color: AppTheme.surfaceContainerHigh,
                    child: Column(
                      children: [
                        Text(
                          'ПИКАП КОД',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Покажите на кассе для получения',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppTheme.outline,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          color: Colors.white,
                          child: QrImageView(
                            data: order.id,
                            version: QrVersions.auto,
                            size: 140.0,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Product card — Tonal layering, no borders, editorial spacing.
class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/client/product/${product.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: AppTheme.surfaceContainer,
              child: product.imageUrl != null
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              letterSpacing: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          if (product.category != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: AppTheme.primary,
              child: Text(
                product.category!.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onPrimary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          Text(
            '${product.price.toStringAsFixed(0)} ₸',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _imagePlaceholder() {
    return Container(
      color: AppTheme.surfaceContainerHigh,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: AppTheme.outline,
        ),
      ),
    );
  }
}
