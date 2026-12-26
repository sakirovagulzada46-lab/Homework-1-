// main.dart
import 'package:flutter/material.dart';

import 'cart_notifier.dart';

void main() => runApp(const MaterialApp(home: ShopPage()));

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final cart = CartNotifier();
  final isGrid = ValueNotifier(false);
  late final future = loadProducts();

  @override
  void dispose() {
    cart.dispose();
    isGrid.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Магазин'),
        actions: [
          ListenableBuilder(
            listenable: cart,
            builder: (_, __) => Row(
              children: [
                Text('${cart.items.length}'),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: cart.clear,
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListenableBuilder(
          listenable: cart,
          builder: (_, __) =>
              Center(child: Text('В корзине: ${cart.items.length}')),
        ),
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Builder(
                builder: (ctx) => TextButton(
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                  child: const Text('Меню'),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: isGrid,
                builder: (_, v, __) => IconButton(
                  icon: Icon(v ? Icons.list : Icons.grid_view),
                  onPressed: () => isGrid.value = !v,
                ),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: future,
              builder: (_, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) return Center(child: Text('${snap.error}'));
                final list = snap.data!;
                return ValueListenableBuilder<bool>(
                  valueListenable: isGrid,
                  builder: (_, v, __) => v
                      ? GridView.count(
                          crossAxisCount: 2,
                          children: [
                            for (final p in list)
                              Card(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(p.title),
                                    ElevatedButton(
                                      onPressed: () => cart.add(p),
                                      child: const Text('+'),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        )
                      : ListView(
                          children: [
                            for (final p in list)
                              ListTile(
                                title: Text(p.title),
                                subtitle: Text('${p.price} сом'),
                                trailing: ElevatedButton(
                                  onPressed: () => cart.add(p),
                                  child: const Text('+'),
                                ),
                              ),
                          ],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
