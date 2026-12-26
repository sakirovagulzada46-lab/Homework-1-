// cart_notifier.dart
import 'package:flutter/foundation.dart';

class Product {
  final String title;
  final int price;
  const Product(this.title, this.price);
}

class CartNotifier extends ChangeNotifier {
  final List<Product> items = [];

  void add(Product p) {
    items.add(p);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

Future<List<Product>> loadProducts() async {
  await Future<void>.delayed(const Duration(seconds: 2));
  return const [
    Product('Наушники', 2500),
    Product('Клавиатура', 4200),
    Product('Мышь', 1800),
    Product('Коврик', 900),
  ];
}
