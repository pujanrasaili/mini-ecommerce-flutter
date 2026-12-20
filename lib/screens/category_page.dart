import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../services/favourites_service.dart';
import '../widgets/cart_button.dart';

import '../data/product_data.dart';
import '../widgets/product_card.dart';

class CategoryPage extends StatelessWidget {
  final String categoryName;

  final CartService cart;
  final FavouritesService favourites;

  const CategoryPage({
    super.key,
    required this.categoryName,
    required this.cart,
    required this.favourites,
  });

  @override
  Widget build(BuildContext context) {
    // filter the products of the selected category
    final items = categoryName == 'All Products'
        ? allProducts
        : allProducts.where((p) => p.category == categoryName).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        actions: [CartButton(cart: cart)],
      ),
      body: SafeArea(
        child: items.isEmpty
            ? const Center(child: Text('No products found'))
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                itemBuilder: (context, index) {
                  return ProductCard(
                    product: items[index],
                    cart: cart,
                    favourites: favourites,
                  );
                },
              ),
      ),
    );
  }
}
