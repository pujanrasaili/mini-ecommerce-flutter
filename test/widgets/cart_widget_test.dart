import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/data/product_data.dart';
import 'package:mini_ecommerce_flutter/screens/cart_page.dart';
import 'package:mini_ecommerce_flutter/screens/category_page.dart';
import 'package:mini_ecommerce_flutter/screens/product_details_page.dart';
import 'package:mini_ecommerce_flutter/services/cart_service.dart';
import 'package:mini_ecommerce_flutter/services/favourites_service.dart';

void main() {
  late CartService cart;
  late FavouritesService favourites;

  setUp(() {
    cart = CartService();
    favourites = FavouritesService();
  });

  tearDown(() {
    cart.dispose();
    favourites.dispose();
  });

  Future<void> showScreen(WidgetTester tester, Widget screen) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 915);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  test('currency formatting preserves fractional amounts', () {
    expect(formatCartMoney(350000), 'Rs. 3500');
    expect(formatCartMoney(1999), 'Rs. 19.99');
    expect(formatCartMoney(1905), 'Rs. 19.05');
  });

  testWidgets('empty cart displays an empty state', (tester) async {
    await showScreen(tester, CartPage(cart: cart));

    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('cart quantity controls update subtotal', (tester) async {
    cart.add(allProducts.first);

    await showScreen(tester, CartPage(cart: cart));

    expect(find.text('Quantity: 1'), findsOneWidget);
    expect(find.text('Rs. 3500'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase Wireless Headphones quantity'));
    await tester.pumpAndSettle();

    expect(find.text('Quantity: 2'), findsOneWidget);
    expect(find.text('Rs. 7000'), findsOneWidget);

    await tester.tap(find.byTooltip('Decrease Wireless Headphones quantity'));
    await tester.pumpAndSettle();

    expect(find.text('Quantity: 1'), findsOneWidget);
    expect(find.text('Rs. 3500'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove Wireless Headphones'));
    await tester.pumpAndSettle();

    expect(cart.isEmpty, isTrue);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('product details adds an item and updates cart badge', (
    tester,
  ) async {
    await showScreen(
      tester,
      ProductDetailsPage(
        product: allProducts.first,
        cart: cart,
        favourites: favourites,
      ),
    );

    expect(find.byTooltip('Cart (0)'), findsOneWidget);

    await tester.ensureVisible(find.text('Add to Cart'));
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();

    expect(cart.itemCount, 1);
    expect(find.byTooltip('Cart (1)'), findsOneWidget);

    await tester.tap(find.byTooltip('Cart (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Shopping Cart'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Rs. 3500'), findsOneWidget);
  });

  testWidgets('category navigation shares the same cart', (tester) async {
    await showScreen(
      tester,
      CategoryPage(
        categoryName: 'Electronics',
        cart: cart,
        favourites: favourites,
      ),
    );

    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add to Cart'));
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();

    expect(cart.quantityOf(allProducts.first.id), 1);
    expect(find.byTooltip('Cart (1)'), findsOneWidget);
  });
}
