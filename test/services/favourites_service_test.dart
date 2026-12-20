import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/data/product_data.dart';
import 'package:mini_ecommerce_flutter/services/favourites_service.dart';

void main() {
  late FavouritesService favourites;

  setUp(() {
    favourites = FavouritesService();
  });

  tearDown(() {
    favourites.dispose();
  });

  test('new favourites collection is empty', () {
    expect(favourites.isEmpty, isTrue);
    expect(favourites.count, 0);
    expect(favourites.products, isEmpty);
  });

  test('toggle adds a product', () {
    final product = allProducts.first;

    favourites.toggle(product);

    expect(favourites.contains(product.id), isTrue);
    expect(favourites.count, 1);
    expect(favourites.products.single, product);
  });

  test('second toggle removes the same product', () {
    final product = allProducts.first;

    favourites.toggle(product);
    favourites.toggle(product);

    expect(favourites.contains(product.id), isFalse);
    expect(favourites.isEmpty, isTrue);
  });

  test('multiple products are managed independently', () {
    favourites.toggle(allProducts[0]);
    favourites.toggle(allProducts[1]);

    expect(favourites.count, 2);

    favourites.remove(allProducts[0].id);

    expect(favourites.count, 1);
    expect(favourites.contains(allProducts[1].id), isTrue);
  });

  test('clearing favourites removes all products', () {
    favourites.toggle(allProducts[0]);
    favourites.toggle(allProducts[1]);

    favourites.clear();

    expect(favourites.isEmpty, isTrue);
    expect(favourites.count, 0);
  });

  test('unknown products do not trigger notifications', () {
    var notifications = 0;

    favourites.addListener(() => notifications++);

    favourites.remove('unknown');
    favourites.clear();

    expect(notifications, 0);
  });

  test('listeners receive each actual change', () {
    var notifications = 0;

    favourites.addListener(() => notifications++);

    favourites.toggle(allProducts[0]);
    favourites.toggle(allProducts[1]);
    favourites.remove(allProducts[0].id);
    favourites.clear();

    expect(notifications, 4);
  });

  test('favourites list cannot be externally modified', () {
    favourites.toggle(allProducts.first);

    expect(() => favourites.products.clear(), throwsUnsupportedError);

    expect(favourites.count, 1);
  });

  test('separate favourites instances are independent', () {
    final other = FavouritesService();
    addTearDown(other.dispose);

    favourites.toggle(allProducts.first);

    expect(other.isEmpty, isTrue);
  });
}
