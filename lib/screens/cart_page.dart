import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../theme/app_colors.dart';
import '../widgets/product_image.dart';

String formatCartMoney(int minorUnits) {
  final rupees = minorUnits ~/ 100;
  final paisa = minorUnits % 100;

  if (paisa == 0) return 'Rs. $rupees';

  return 'Rs. $rupees.${paisa.toString().padLeft(2, '0')}';
}

class CartPage extends StatelessWidget {
  final CartService cart;

  const CartPage({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Cart')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, child) {
            if (cart.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 64,
                      color: AppColors.softText,
                    ),
                    SizedBox(height: 16),
                    Text('Your cart is empty', style: TextStyle(fontSize: 18)),
                  ],
                ),
              );
            }

            final items = cart.items;

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _CartProduct(item: items[index], cart: cart);
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  color: AppColors.card,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Subtotal',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        formatCartMoney(cart.subtotalMinorUnits),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.priceColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CartProduct extends StatelessWidget {
  final CartItem item;
  final CartService cart;

  const _CartProduct({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    return Card(
      color: AppColors.card,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ProductImage(url: product.image, icon: product.icon),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${formatCartMoney(item.unitPriceMinorUnits)} each',
                        style: const TextStyle(color: AppColors.priceColor),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${product.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => cart.remove(product.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Decrease ${product.name} quantity',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => cart.decrement(product.id),
                ),
                Text('Quantity: ${item.quantity}'),
                IconButton(
                  tooltip: 'Increase ${product.name} quantity',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => cart.add(product),
                ),
                const SizedBox(width: 12),
                Text(
                  'Total: ${formatCartMoney(item.subtotalMinorUnits)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
