import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/models/product.dart';

part 'cart_provider.g.dart';

class CartItem {
  final Product product;
  final String? size;
  final DateTime? readyDate;

  CartItem({required this.product, this.size, this.readyDate});
}

@riverpod
class Cart extends _$Cart {
  @override
  List<CartItem> build() => [];

  void addItem(Product product, String? size, {DateTime? readyDate}) {
    state = [...state, CartItem(product: product, size: size, readyDate: readyDate)];
  }

  void removeItem(int index) {
    final newState = [...state];
    newState.removeAt(index);
    state = newState;
  }

  void clear() {
    state = [];
  }

  double get totalPrice {
    return state.fold(0, (sum, item) => sum + item.product.price);
  }
}
