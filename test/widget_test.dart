import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:namer_app/data/demo_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/models/clothing.dart';
import 'package:namer_app/main.dart';
import 'package:namer_app/providers/shop_provider.dart';
import 'package:namer_app/services/local_store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('login shows Firebase setup guidance when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(const LoomApp(firebaseEnabled: false));

    expect(find.text('LOOM FASHION'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(
      find.textContaining('Firebase n’est pas initialisé'),
      findsOneWidget,
    );
  });

  testWidgets('demo buyer opens the local shopping experience', (tester) async {
    await tester.pumpWidget(const LoomApp(firebaseEnabled: false));
    await tester.enterText(find.byType(TextField).first, 'demo');
    await tester.enterText(find.byType(TextField).last, 'demo123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FEMME'));
    await tester.pumpAndSettle();

    expect(find.text('Acheter'), findsOneWidget);
    expect(find.text('Favoris'), findsOneWidget);
    expect(find.text('Assistant'), findsNothing);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profilePassword')), findsOneWidget);
    expect(find.text('••••••••'), findsOneWidget);
    expect(find.byKey(const ValueKey('profileAddGarment')), findsNothing);
  });

  testWidgets('demo seller retains a catalogue and order workspace', (
    tester,
  ) async {
    await tester.pumpWidget(const LoomApp(firebaseEnabled: false));
    await tester.enterText(find.byType(TextField).first, 'admin');
    await tester.enterText(find.byType(TextField).last, 'admin123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.text('Commandes'), findsOneWidget);
    expect(find.text('Ajouter'), findsOneWidget);

    await tester.tap(find.text('Commandes').last);
    await tester.pumpAndSettle();
    expect(find.text('Commandes à traiter'), findsOneWidget);

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    final addGarment = find.byKey(const ValueKey('profileAddGarment'));
    expect(addGarment, findsOneWidget);
    await tester.tap(addGarment);
    await tester.pumpAndSettle();
    expect(find.text('Ajouter une pièce'), findsOneWidget);
  });

  testWidgets('technician opens the application management workspace', (
    tester,
  ) async {
    await tester.pumpWidget(const LoomApp(firebaseEnabled: false));
    await tester.enterText(find.byType(TextField).first, 'tech');
    await tester.enterText(find.byType(TextField).last, 'tech123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('LOOM // ADMIN'), findsOneWidget);
    expect(find.text('Vue d’ensemble'), findsOneWidget);
    expect(find.text('Gérer le catalogue'), findsOneWidget);
    expect(find.text('Comptes'), findsOneWidget);

    await tester.tap(find.text('Catalogue').last);
    await tester.pumpAndSettle();
    expect(find.text('Gestion du catalogue'), findsOneWidget);
    expect(find.text('Modifier'), findsNothing);
    expect(find.byTooltip('Actions sur l’article'), findsWidgets);

    await tester.tap(find.byTooltip('Actions sur l’article').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier').last);
    await tester.pumpAndSettle();
    expect(find.text('Modifier l’article'), findsOneWidget);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Article modifié et enregistré.'), findsOneWidget);
  });

  test('technician can edit and remove catalog products', () async {
    final shop = ShopProvider(LocalStore());
    expect(await shop.login('tech', 'tech123'), isTrue);
    final original = shop.clothes.first;
    final changed = Clothing(
      id: original.id,
      title: 'Veste mise à jour',
      category: original.category,
      size: original.size,
      brand: original.brand,
      price: original.price + 10,
      imageUrl: original.imageUrl,
      imageBytes: original.imageBytes,
      color: original.color,
      style: original.style,
      pattern: original.pattern,
      description: original.description,
      popularity: original.popularity,
      createdAt: original.createdAt,
    );

    expect(await shop.updateClothing(changed), isTrue);
    expect(shop.clothes.first.title, 'Veste mise à jour');
    expect(await shop.removeClothing(changed.id), isTrue);
    expect(shop.clothes.any((item) => item.id == changed.id), isFalse);
  });

  test('account registration requires Firebase when it is disabled', () async {
    final shop = ShopProvider(LocalStore());
    expect(
      await shop.register(
        email: 'vendeur@example.com',
        password: 'password123',
        seller: false,
      ),
      isFalse,
    );
    expect(shop.errorMessage, contains('Firebase n’est pas configuré'));
  });

  testWidgets('catalog search matches multiple terms in any order', (
    tester,
  ) async {
    await tester.pumpWidget(const LoomApp(firebaseEnabled: false));
    await tester.enterText(find.byType(TextField).first, 'demo');
    await tester.enterText(find.byType(TextField).last, 'demo123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FEMME'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('catalogSearch')),
      'sable mango',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('1 article(s)'), findsOneWidget);
  });

  test('cart quantities are reflected in checkout totals', () async {
    final shop = ShopProvider(LocalStore());
    await shop.login('demo', 'demo123');
    final item = shop.clothes.first;

    await shop.addToCart(item);
    await shop.addToCart(item);

    expect(shop.cartItemCount, 2);
    expect(shop.total, item.price * 2);

    await shop.setCartQuantity(item, 1);
    expect(shop.total, item.price);
    await shop.checkout();

    expect(shop.cart, isEmpty);
    expect(shop.cartItemCount, 0);
    expect(shop.orders.first.items, hasLength(1));
    expect(shop.orders.first.total, item.price);
  });

  test('cart is restored for the same local account', () async {
    final firstSession = ShopProvider(LocalStore());
    await firstSession.login('demo', 'demo123');
    final item = firstSession.clothes.first;
    await firstSession.addToCart(item);
    await firstSession.addToCart(item);

    final nextSession = ShopProvider(LocalStore());
    await nextSession.login('demo', 'demo123');

    expect(nextSession.cartItemCount, 2);
    expect(nextSession.quantityFor(nextSession.clothes.first), 2);
    expect(nextSession.total, item.price * 2);
  });

  test(
    'recently viewed products are ordered and restored per account',
    () async {
      final firstSession = ShopProvider(LocalStore());
      await firstSession.login('demo', 'demo123');
      final first = firstSession.clothes[0];
      final second = firstSession.clothes[1];

      await firstSession.recordRecentlyViewed(first);
      await firstSession.recordRecentlyViewed(second);
      await firstSession.recordRecentlyViewed(first);

      final nextSession = ShopProvider(LocalStore());
      await nextSession.login('demo', 'demo123');

      expect(nextSession.recentlyViewed.map((item) => item.id), [
        first.id,
        second.id,
      ]);
    },
  );

  test('local catalog round trips product image bytes', () async {
    final store = LocalStore();
    final item = Clothing(
      id: 'local-photo',
      title: 'Veste locale',
      category: 'Veste',
      size: 'M',
      brand: 'LOOM',
      price: 50,
      imageUrl: '',
      imageBytes: Uint8List.fromList([0, 1, 2, 255]),
    );

    expect(await store.writeCatalog([item]), isTrue);
    final restored = await store.readCatalog();

    expect(restored.single.title, 'Veste locale');
    expect(restored.single.imageBytes, orderedEquals([0, 1, 2, 255]));
  });

  test('demo catalogue contains several known brands', () async {
    final store = LocalStore();
    final catalog = await store.mergeCatalogSeeds(
      buildDemoCatalog(),
      version: demoCatalogVersion,
    );

    expect(catalog.length, greaterThanOrEqualTo(18));
    expect(
      catalog.map((item) => item.brand),
      containsAll(['Nike', 'Adidas', 'Zara', "Levi's", 'Lacoste']),
    );
  });

  test(
    'catalogue migration preserves custom items and stays idempotent',
    () async {
      final store = LocalStore();
      final customItem = Clothing(
        id: 'seller-item',
        title: 'Article vendeur',
        category: 'Haut',
        size: 'M',
        brand: 'LOOM',
        price: 25,
        imageUrl: '',
      );
      await store.writeCatalog([customItem]);

      final migrated = await store.mergeCatalogSeeds(
        buildDemoCatalog(),
        version: demoCatalogVersion,
      );
      expect(migrated.map((item) => item.id), contains('seller-item'));
      expect(migrated.map((item) => item.brand), contains('Nike'));

      await store.writeCatalog([customItem]);
      final reopened = await store.mergeCatalogSeeds(
        buildDemoCatalog(),
        version: demoCatalogVersion,
      );
      expect(reopened.map((item) => item.id), ['seller-item']);
    },
  );
}
