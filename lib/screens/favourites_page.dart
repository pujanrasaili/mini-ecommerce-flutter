import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../services/favourites_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_card.dart';

class FavouritesPage extends StatelessWidget {
  final CartService cart;
  final FavouritesService favourites;

  const FavouritesPage({
    super.key,
    required this.cart,
    required this.favourites,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [CartButton(cart: cart)],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: favourites,
          builder: (context, child) {
            final products = favourites.products;

            if (products.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 64,
                      color: AppColors.softText,
                    ),
                    SizedBox(height: 16),
                    Text('No favourites yet', style: TextStyle(fontSize: 18)),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  key: ValueKey(product.id),
                  product: product,
                  cart: cart,
                  favourites: favourites,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
