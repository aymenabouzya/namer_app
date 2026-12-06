import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing.dart';
import '../models/fashion_order.dart';

class LocalStore {
  static const _themeKey = 'loom.theme.dark';
  static const _favoritesKey = 'loom.favorites';
  static const _ordersKey = 'loom.orders';
  static const _catalogKey = 'loom.catalog';
  static const _catalogSeedVersionKey = 'loom.catalog.seed_version';
  static const _profileKey = 'loom.profile';
  static const _recentlyViewedKey = 'loom.recently-viewed';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<bool> readDarkMode() async => await _prefs.getBool(_themeKey) ?? true;
  Future<void> writeDarkMode(bool value) => _prefs.setBool(_themeKey, value);

  Future<List<Map<String, dynamic>>> readReviews(String productId) async {
    final raw = await _prefs.getString('loom.reviews.$productId');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeReviews(
    String productId,
    List<Map<String, dynamic>> reviews,
  ) => _prefs.setString('loom.reviews.$productId', jsonEncode(reviews));

  Future<Set<String>> readFavorites(String userId) async =>
      (await _prefs.getStringList('$_favoritesKey.$userId') ?? <String>{})
          .toSet();
  Future<void> writeFavorites(String userId, Set<String> values) =>
      _prefs.setStringList('$_favoritesKey.$userId', values.toList());

  Future<List<String>> readRecentlyViewed(String userId) async =>
      (await _prefs.getStringList('$_recentlyViewedKey.$userId') ?? [])
          .take(10)
          .toList();

  Future<void> writeRecentlyViewed(String userId, List<String> productIds) =>
      _prefs.setStringList(
        '$_recentlyViewedKey.$userId',
        productIds.take(10).toList(),
      );

  Future<List<(Clothing, int)>> readCart(String userId) async {
    final raw = await _prefs.getString('loom.cart.$userId');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((entry) {
        final json = Map<String, dynamic>.from(entry as Map);
        final product = Clothing.fromJson(
          Map<String, dynamic>.from(json['product'] as Map),
        );
        final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
        return (product, quantity.clamp(1, 30).toInt());
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeCart(
    String userId,
    List<Clothing> products,
    Map<String, int> quantities,
  ) => _prefs.setString(
    'loom.cart.$userId',
    jsonEncode(
      products
          .map(
            (product) => {
              'product': product.toJson(),
              'quantity': quantities[product.id] ?? 1,
            },
          )
          .toList(),
    ),
  );

  Future<List<FashionOrder>> readOrders(String userId) async {
    final raw = await _prefs.getString('$_ordersKey.$userId');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((entry) {
        final json = entry as Map<String, dynamic>;
        return FashionOrder(
          id: json['id'] as String,
          userId: userId,
          items: (json['items'] as List)
              .map(
                (item) =>
                    Clothing.fromJson(Map<String, dynamic>.from(item as Map)),
              )
              .toList(),
          total: (json['total'] as num).toDouble(),
          createdAt: DateTime.parse(json['createdAt'] as String),
          status: json['status'] as String? ?? 'À confirmer',
          paymentStatus: json['paymentStatus'] as String? ?? 'Non payé',
          paymentMethod:
              json['paymentMethod'] as String? ?? 'Paiement à la livraison',
          customerName: json['customerName'] as String? ?? '',
          customerPhone: json['customerPhone'] as String? ?? '',
          deliveryAddress: json['deliveryAddress'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeOrders(String userId, List<FashionOrder> orders) =>
      _prefs.setString(
        '$_ordersKey.$userId',
        jsonEncode(orders.map((order) => order.toJson()).toList()),
      );

  Future<List<FashionOrder>> readAllLocalOrders() async {
    final raw = await _prefs.getString('$_ordersKey.local.all');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((entry) {
        final json = Map<String, dynamic>.from(entry as Map);
        return FashionOrder(
          id: json['id'] as String,
          userId: json['userId'] as String? ?? 'local',
          items: (json['items'] as List)
              .map(
                (item) =>
                    Clothing.fromJson(Map<String, dynamic>.from(item as Map)),
              )
              .toList(),
          total: (json['total'] as num).toDouble(),
          createdAt: DateTime.parse(json['createdAt'] as String),
          status: json['status'] as String? ?? 'À confirmer',
          paymentStatus: json['paymentStatus'] as String? ?? 'Non payé',
          paymentMethod:
              json['paymentMethod'] as String? ?? 'Paiement à la livraison',
          customerName: json['customerName'] as String? ?? '',
          customerPhone: json['customerPhone'] as String? ?? '',
          deliveryAddress: json['deliveryAddress'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeAllLocalOrders(List<FashionOrder> orders) async {
    await _prefs.setString(
      '$_ordersKey.local.all',
      jsonEncode(orders.map((order) => order.toJson()).toList()),
    );
    final byUser = <String, List<FashionOrder>>{};
    for (final order in orders) {
      byUser.putIfAbsent(order.userId, () => []).add(order);
    }
    for (final entry in byUser.entries) {
      await writeOrders(entry.key, entry.value);
    }
  }

  Future<List<Clothing>> readCatalog() async {
    final raw = await _prefs.getString(_catalogKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map(
            (entry) =>
                Clothing.fromJson(Map<String, dynamic>.from(entry as Map)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Adds newly shipped demo products once per catalogue version while
  /// preserving existing edits, seller listings, and technician deletions.
  Future<List<Clothing>> mergeCatalogSeeds(
    List<Clothing> seeds, {
    required int version,
    Set<String> obsoleteSeedPrefixes = const {},
  }) async {
    final savedVersion = await _prefs.getInt(_catalogSeedVersionKey) ?? 0;
    final savedCatalog = await readCatalog();
    if (savedVersion >= version) return savedCatalog;

    final mergedById = <String, Clothing>{};
    final seenSeedPhotos = <String>{};
    for (final item in savedCatalog) {
      if (obsoleteSeedPrefixes.any(item.id.startsWith)) continue;
      if (item.id.startsWith('seed-') && item.imageUrl.isNotEmpty) {
        final photoId = item.imageUrl.split('/').last.split('?').first;
        if (!seenSeedPhotos.add(photoId)) continue;
      }
      mergedById[item.id] = item;
    }
    for (final item in seeds) {
      mergedById.putIfAbsent(item.id, () => item);
    }
    final mergedCatalog = mergedById.values.toList();
    await writeCatalog(mergedCatalog);
    await _prefs.setInt(_catalogSeedVersionKey, version);
    return mergedCatalog;
  }

  Future<bool> writeCatalog(List<Clothing> catalog) async {
    // Keep local photo storage bounded so browser preferences don't grow
    // without limit. Newer listings keep their photos first.
    var remainingImageBytes = 2 * 1024 * 1024;
    var allImagesSaved = true;
    final entries = <Map<String, dynamic>>[];
    for (final item in catalog.reversed) {
      final json = item.toJson();
      final bytes = item.imageBytes;
      if (bytes != null) {
        if (bytes.lengthInBytes <= remainingImageBytes) {
          json['localImageBase64'] = base64Encode(bytes);
          remainingImageBytes -= bytes.lengthInBytes;
        } else {
          allImagesSaved = false;
        }
      }
      entries.add(json);
    }
    await _prefs.setString(_catalogKey, jsonEncode(entries.reversed.toList()));
    return allImagesSaved;
  }

  Future<Map<String, dynamic>?> readProfile(String userId) async {
    final raw = await _prefs.getString('$_profileKey.$userId');
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeProfile(String userId, Map<String, Object?> profile) =>
      _prefs.setString('$_profileKey.$userId', jsonEncode(profile));
}
