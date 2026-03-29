import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../data/models/product.dart';
import '../data/repositories/product_repository.dart';
import '../providers/cart_provider.dart';

/// Product Detail — Full-screen editorial product page.
/// Replaces the old bottom sheet approach.
class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final bool _isLoading = false;
  String? _selectedSize;

  void _addToCart(Product product, {DateTime? readyDate}) {
    HapticFeedback.lightImpact();
    if (product.sizes.isNotEmpty && _selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ВЫБЕРИТЕ РАЗМЕР',
            style: GoogleFonts.inter(letterSpacing: 2),
          ),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ref.read(cartProvider.notifier).addItem(product, _selectedSize, readyDate: readyDate);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ДОБАВЛЕНО В КОРЗИНУ',
          style: GoogleFonts.inter(letterSpacing: 2),
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return productsAsync.when(
      data: (products) {
        final product = products.firstWhere(
          (p) => p.id == widget.productId,
          orElse: () => products.first,
        );
        return _buildContent(context, product);
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.primary,
            strokeWidth: 2,
          ),
        ),
      ),
      error: (err, _) => Scaffold(
        body: Center(child: Text('Ошибка: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 480,
                  width: double.infinity,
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
                Positioned(
                  top: 0,
                  left: 0,
                  child: SafeArea(
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        color: AppTheme.surface.withValues(alpha: 0.9),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                      ),
                      onPressed: () => context.go('/client'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (product.isPreorder)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          margin: const EdgeInsets.only(bottom: 16, right: 8),
                          color: AppTheme.primary,
                          child: Text(
                            'ПРЕДЗАКАЗ',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.onPrimary,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      if (product.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          margin: const EdgeInsets.only(bottom: 16),
                          color: AppTheme.primary,
                          child: Text(
                            product.category!.toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.onPrimary,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                    ],
                  ),

                  Text(
                    product.name.toUpperCase(),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      letterSpacing: 1,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    '${product.price.toStringAsFixed(0)} ₸',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Container(height: 1, color: AppTheme.outlineVariant),
                  const SizedBox(height: 24),

                  if (product.description != null) ...[
                    Text(
                      'ОПИСАНИЕ',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description!,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                  ],

                  if (product.sizes.isNotEmpty) ...[
                    Text(
                      'РАЗМЕР',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: product.sizes.map((size) {
                        final isSelected = size == _selectedSize;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedSize = size),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              margin: EdgeInsets.only(
                                right: size != product.sizes.last ? 6 : 0,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primary
                                      : AppTheme.outlineVariant,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                size,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? AppTheme.onPrimary
                                      : AppTheme.primary,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                  ],

                  if (product.material != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      color: AppTheme.surfaceContainer,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'СОСТАВ И УХОД',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.outline,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Материал: ${product.material}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppTheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                          if (product.color != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Цвет: ${product.color}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(
            top: BorderSide(color: AppTheme.outlineVariant, width: 1),
          ),
        ),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading
                ? null
                : () async {
                    final p = ref.read(productsProvider).value!.firstWhere(
                        (p) => p.id == widget.productId,
                        orElse: () => ref.read(productsProvider).value!.first);

                    if (p.isPreorder) {
                      final date = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.now().add(const Duration(days: 14)),
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 180)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: AppTheme.primary,
                                onPrimary: AppTheme.onPrimary,
                                onSurface: AppTheme.primary,
                              ),
                              textButtonTheme: TextButtonThemeData(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.primary,
                                ),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (date != null) {
                        _addToCart(p, readyDate: date);
                      }
                    } else {
                      _addToCart(p);
                    }
                  },
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    product.isPreorder
                        ? 'ОФОРМИТЬ ПРЕДЗАКАЗ'
                        : 'ДОБАВИТЬ В КОРЗИНУ',
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppTheme.surfaceContainerHigh,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.image_outlined,
              size: 48,
              color: AppTheme.outline,
            ),
            const SizedBox(height: 8),
            Text(
              'ФОТО ТОВАРА',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11,
                color: AppTheme.outline,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
