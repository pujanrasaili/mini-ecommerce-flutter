import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/data/product_data.dart';
import 'package:mini_ecommerce_flutter/screens/category_page.dart';
import 'package:mini_ecommerce_flutter/screens/favourites_page.dart';
import 'package:mini_ecommerce_flutter/services/cart_service.dart';
import 'package:mini_ecommerce_flutter/services/favourites_service.dart';
import 'package:mini_ecommerce_flutter/widgets/product_card.dart';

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

  testWidgets('empty favourites page displays an empty state', (tester) async {
    await showScreen(
      tester,
      FavouritesPage(cart: cart, favourites: favourites),
    );

    expect(find.text('No favourites yet'), findsOneWidget);
  });

  testWidgets('category and product details synchronize favourites', (
    tester,
  ) async {
    final product = allProducts.first;

    await showScreen(
      tester,
      CategoryPage(
        categoryName: 'Electronics',
        cart: cart,
        favourites: favourites,
      ),
    );

    final add = find.byTooltip('Add ${product.name} to favourites');

    final remove = find.byTooltip('Remove ${product.name} from favourites');

    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(favourites.contains(product.id), isTrue);
    expect(remove, findsOneWidget);

    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();

    expect(remove, findsOneWidget);

    await tester.tap(remove);
    await tester.pumpAndSettle();

    expect(favourites.contains(product.id), isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(add, findsOneWidget);
  });

  testWidgets('removing favourites updates the list and empty state', (
    tester,
  ) async {
    favourites.toggle(allProducts[0]);
    favourites.toggle(allProducts[1]);

    await showScreen(
      tester,
      FavouritesPage(cart: cart, favourites: favourites),
    );

    expect(find.text(allProducts[0].name), findsOneWidget);
    expect(find.text(allProducts[1].name), findsOneWidget);

    await tester.tap(
      find.byTooltip('Remove ${allProducts[0].name} from favourites'),
    );
    await tester.pumpAndSettle();

    expect(find.text(allProducts[0].name), findsNothing);
    expect(favourites.count, 1);

    await tester.tap(
      find.byTooltip('Remove ${allProducts[1].name} from favourites'),
    );
    await tester.pumpAndSettle();

    expect(favourites.isEmpty, isTrue);
    expect(find.text('No favourites yet'), findsOneWidget);
  });

  testWidgets('favourite products can be added to the shopping cart', (
    tester,
  ) async {
    final product = allProducts.first;
    favourites.toggle(product);

    await showScreen(
      tester,
      FavouritesPage(cart: cart, favourites: favourites),
    );

    await tester.tap(find.text('View Details'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add to Cart'));
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();

    expect(cart.quantityOf(product.id), 1);
    expect(favourites.contains(product.id), isTrue);
    expect(find.byTooltip('Cart (1)'), findsOneWidget);
  });

  testWidgets('duplicate product cards share favourite state', (tester) async {
    final product = allProducts.first;

    await showScreen(
      tester,
      Scaffold(
        body: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 2; i++)
                SizedBox(
                  width: 170,
                  height: 295,
                  child: ProductCard(
                    product: product,
                    cart: cart,
                    favourites: favourites,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    final add = find.byTooltip('Add ${product.name} to favourites');

    final remove = find.byTooltip('Remove ${product.name} from favourites');

    expect(add, findsNWidgets(2));

    await tester.tap(add.first);
    await tester.pumpAndSettle();

    expect(remove, findsNWidgets(2));
    expect(favourites.count, 1);

    await tester.tap(remove.last);
    await tester.pumpAndSettle();

    expect(add, findsNWidgets(2));
    expect(favourites.isEmpty, isTrue);
  });
}
