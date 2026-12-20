import 'package:flutter/material.dart';

import '../screens/cart_page.dart';
import '../services/cart_service.dart';

class CartButton extends StatelessWidget {
  final CartService cart;

  const CartButton({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, child) {
        return IconButton(
          tooltip: 'Cart (${cart.itemCount})',
          icon: Badge.count(
            count: cart.itemCount,
            isLabelVisible: cart.itemCount > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CartPage(cart: cart)),
            );
          },
        );
      },
    );
  }
}
