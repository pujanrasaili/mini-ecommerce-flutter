import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../services/favourites_service.dart';
import '../widgets/cart_button.dart';

import '../data/product_data.dart';
import '../models/product.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_item.dart';
import '../widgets/product_card.dart';
import 'category_page.dart';
import 'favourites_page.dart';

class HomePage extends StatefulWidget {
  final SessionService service;
  final AuthSession session;
  final VoidCallback onLoggedOut;

  const HomePage({
    super.key,
    required this.service,
    required this.session,
    required this.onLoggedOut,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _cart = CartService();
  final _favourites = FavouritesService();
  final searchController = TextEditingController();
  final searchFocus = FocusNode();
  String query = '';
  bool _loggingOut = false;

  Future<void> logout() async {
    if (_loggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _loggingOut = true);

    try {
      final remoteConfirmed = await widget.service.logout();

      if (!mounted) return;

      if (!remoteConfirmed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Signed out locally. Server logout could not be confirmed.',
            ),
          ),
        );
      }

      _cart.clear();
      _favourites.clear();
      widget.onLoggedOut();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not clear the session. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  void dispose() {
    _cart.dispose();
    _favourites.dispose();
    searchController.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  // products that match the search text (name or category)
  List<Product> get searchResults {
    final text = query.toLowerCase();
    return allProducts.where((p) {
      return p.name.toLowerCase().contains(text) ||
          p.category.toLowerCase().contains(text);
    }).toList();
  }

  Widget sectionTitle(String title, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 8, 10),
      child: Row(
        children: [
          Container(width: 4, height: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ?action,
        ],
      ),
    );
  }

  Widget searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: searchController,
        focusNode: searchFocus,
        onChanged: (value) {
          setState(() {
            query = value.trim();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search products or categories',
          prefixIcon: const Icon(Icons.search, color: AppColors.ink),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      query = '';
                    });
                  },
                ),
          filled: true,
          fillColor: AppColors.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: AppColors.accent, width: 2),
          ),
        ),
      ),
    );
  }

  Widget homeContent() {
    final popularProducts = allProducts.take(6).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          BannerCarousel(cart: _cart, favourites: _favourites),

          // categories
          sectionTitle('Shop by Category'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: allCategories
                  .map(
                    (category) => CategoryItem(
                      category: category,
                      cart: _cart,
                      favourites: _favourites,
                    ),
                  )
                  .toList(),
            ),
          ),

          // popular products
          sectionTitle(
            'Popular Products',
            action: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryPage(
                      categoryName: 'All Products',
                      cart: _cart,
                      favourites: _favourites,
                    ),
                  ),
                );
              },
              child: const Text('See All →'),
            ),
          ),
          SizedBox(
            height: 295,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: popularProducts.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
                  child: SizedBox(
                    width: 170,
                    child: ProductCard(
                      product: popularProducts[index],
                      cart: _cart,
                      favourites: _favourites,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget resultsView() {
    final results = searchResults;

    if (results.isEmpty) {
      return Center(
        child: Text(
          'No product found for "$query"',
          style: const TextStyle(color: AppColors.softText),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        return ProductCard(
          product: results[index],
          cart: _cart,
          favourites: _favourites,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loggingOut) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt, size: 18, color: AppColors.accent),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'MyShop',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => searchFocus.requestFocus(),
          ),
          IconButton(
            tooltip: 'Favourites',
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      FavouritesPage(favourites: _favourites, cart: _cart),
                ),
              );
            },
          ),
          CartButton(cart: _cart),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _loggingOut ? null : logout,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.session.name.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Hello, ${widget.session.name}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            searchBar(),
            Expanded(child: query.isEmpty ? homeContent() : resultsView()),
          ],
        ),
      ),
    );
  }
}
