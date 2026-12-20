import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/data/product_data.dart';
import 'package:mini_ecommerce_flutter/models/product.dart';
import 'package:mini_ecommerce_flutter/services/cart_service.dart';

void main() {
  late CartService cart;

  setUp(() {
    cart = CartService();
  });

  tearDown(() {
    cart.dispose();
  });

  test('catalog contains unique product IDs', () {
    final ids = allProducts.map((product) => product.id).toSet();

    expect(ids.length, allProducts.length);
    expect(ids.every((id) => id.isNotEmpty), isTrue);
  });

  test('new cart is empty', () {
    expect(cart.isEmpty, isTrue);
    expect(cart.itemCount, 0);
    expect(cart.subtotalMinorUnits, 0);
  });

  test('adding a product creates a cart item', () {
    cart.add(allProducts.first);

    expect(cart.items.length, 1);
    expect(cart.itemCount, 1);
    expect(cart.quantityOf(allProducts.first.id), 1);
  });

  test('adding the same product increases quantity', () {
    cart.add(allProducts.first);
    cart.add(allProducts.first);

    expect(cart.items.length, 1);
    expect(cart.itemCount, 2);
    expect(cart.subtotalMinorUnits, 700000);
  });

  test('different products are stored separately', () {
    cart.add(allProducts[0]);
    cart.add(allProducts[1]);

    expect(cart.items.length, 2);
    expect(cart.subtotalMinorUnits, 870000);
  });

  test('decrement decreases quantity and subtotal', () {
    final product = allProducts.first;

    cart.add(product);
    cart.add(product);
    cart.decrement(product.id);

    expect(cart.quantityOf(product.id), 1);
    expect(cart.subtotalMinorUnits, 350000);
  });

  test('decrementing the last quantity removes the item', () {
    final product = allProducts.first;

    cart.add(product);
    cart.decrement(product.id);

    expect(cart.isEmpty, isTrue);
  });

  test('remove deletes every unit of a product', () {
    final product = allProducts.first;

    cart.add(product);
    cart.add(product);
    cart.remove(product.id);

    expect(cart.itemCount, 0);
  });

  test('unknown products do not trigger notifications', () {
    var notifications = 0;

    cart.addListener(() => notifications++);

    cart.remove('unknown');
    cart.decrement('unknown');
    cart.clear();

    expect(notifications, 0);
  });

  test('clear resets cart totals', () {
    cart.add(allProducts[0]);
    cart.add(allProducts[1]);
    cart.clear();

    expect(cart.items, isEmpty);
    expect(cart.subtotalMinorUnits, 0);
  });

  test('cart instances have independent state', () {
    final otherCart = CartService();
    addTearDown(otherCart.dispose);

    cart.add(allProducts.first);

    expect(otherCart.isEmpty, isTrue);
  });

  test('currency calculations use integer minor units', () {
    final product = Product(
      id: 'fractional',
      name: 'Test product',
      category: 'Test',
      image: '',
      price: 19.99,
      rating: 0,
      description: '',
    );

    cart.add(product);
    cart.add(product);
    cart.add(product);

    expect(cart.subtotalMinorUnits, 5997);
  });

  test('cart items cannot be externally modified', () {
    cart.add(allProducts.first);

    expect(() => cart.items.clear(), throwsUnsupportedError);
    expect(cart.itemCount, 1);
  });

  test('listeners receive cart changes', () {
    var notifications = 0;

    cart.addListener(() => notifications++);

    cart.add(allProducts.first);
    cart.decrement(allProducts.first.id);

    expect(notifications, 2);
  });
}
