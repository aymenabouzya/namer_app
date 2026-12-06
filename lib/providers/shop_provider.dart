import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';
import '../models/fashion_order.dart';
import '../models/managed_firebase_account.dart';
import '../models/user_profile.dart';
import '../data/demo_catalog.dart';
import '../services/firebase_user_directory.dart';
import '../services/local_store.dart';

class ShopProvider extends ChangeNotifier {
  static const maxOrderItems = 30;
  static const _reservedFirebaseEmails = {
    'tech@gmail.com',
    'aymen@gmail.com',
    'nike@gmail.com',
  };

  ShopProvider(this._store, {FirebaseAuth? auth})
    : _auth = auth,
      _firestore = auth == null ? null : FirebaseFirestore.instance,
      clothes = buildDemoCatalog() {
    _catalogLoaded = _restoreCatalog();
    final signedInUser = _auth?.currentUser;
    if (signedInUser != null) {
      _useFirebaseUser(
        signedInUser,
        role: _fallbackRole(signedInUser.email, seller: false),
      );
      unawaited(_restoreSignedInUser());
    }
  }

  final LocalStore _store;
  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _catalogSubscription;
  String? _syncedCatalogUser;
  bool get firebaseEnabled => _auth != null;
  late final Future<void> _catalogLoaded;
  Future<void> _cartWriteQueue = Future<void>.value();
  Future<void> _recentWriteQueue = Future<void>.value();
  final List<Clothing> clothes;
  final List<Clothing> cart = [];
  final Map<String, int> _cartQuantities = {};
  final List<FashionOrder> orders = [];
  final Set<String> favorites = {};
  final List<String> _recentlyViewedIds = [];
  final Map<String, List<Map<String, dynamic>>> _reviews = {};
  final Map<String, UserProfile> _localUsers = {};
  final Map<String, String> _localPasswords = {};
  final List<ManagedFirebaseAccount> firebaseAccounts = [];
  bool loadingFirebaseAccounts = false;
  String? firebaseAccountsError;
  UserProfile? currentUser;
  String userId = 'demo';
  String? errorMessage;
  String? appliedCoupon;
  double get couponDiscount => appliedCoupon == 'LOOM10' ? .10 : 0;

  List<UserProfile> get managedUsers => [
    UserProfile(
      login: 'demo',
      birthday: DateTime(1998, 5, 12),
      address: '',
      postalCode: '',
      city: '',
      isSeller: false,
    ),
    UserProfile(
      login: 'admin',
      birthday: DateTime(1998, 5, 12),
      address: '',
      postalCode: '',
      city: '',
      isSeller: true,
    ),
    UserProfile(
      login: 'tech',
      birthday: DateTime(1998, 5, 12),
      address: '',
      postalCode: '',
      city: '',
      isSeller: false,
      isTechnician: true,
    ),
    ..._localUsers.values,
  ];

  bool updateLocalSellerAccess(UserProfile user, bool enabled) {
    if (currentUser?.isTechnician != true) return false;
    final saved = _localUsers[user.email];
    if (saved == null || saved.isTechnician) return false;
    saved.isSeller = enabled;
    notifyListeners();
    return true;
  }

  bool removeLocalAccount(String email) {
    if (currentUser?.isTechnician != true || email == userId) return false;
    final removed = _localUsers.remove(email);
    _localPasswords.remove(email);
    if (removed == null) return false;
    notifyListeners();
    return true;
  }

  Future<void> _restoreCatalog() async {
    final catalog = await _store.mergeCatalogSeeds(
      clothes,
      version: demoCatalogVersion,
      obsoleteSeedPrefixes: const {
        'seed-expanded-',
        'seed-curated-',
        'seed-hm-dress',
        'seed-mango-blazer',
      },
    );
    clothes
      ..clear()
      ..addAll(catalog);
    notifyListeners();
  }

  Future<bool> login(String usernameOrEmail, String password) async {
    errorMessage = null;
    final normalized = usernameOrEmail.trim().toLowerCase();
    if (_auth != null && normalized.contains('@')) {
      try {
        final credential = await _auth.signInWithEmailAndPassword(
          email: normalized,
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          errorMessage = 'Firebase n’a pas renvoyé de compte utilisateur.';
          return false;
        }
        final role = await _resolveFirebaseRole(user, seller: false);
        if (role == null) {
          errorMessage = 'Ce compte a été désactivé par l’administrateur.';
          return false;
        }
        _useFirebaseUser(user, role: role);
        try {
          await _loadPersonalData();
          if (currentUser?.isAdmin == true) await loadFirebaseAccounts();
        } catch (_) {
          // Authentication succeeded; the account can still open without
          // restoring optional local shopping data.
        }
        notifyListeners();
        return true;
      } on FirebaseAuthException catch (error) {
        errorMessage = _authError(error.code);
        return false;
      } catch (_) {
        errorMessage = 'Connexion Firebase impossible. Réessayez.';
        return false;
      }
    }
    if (_auth != null && !normalized.contains('@')) {
      errorMessage = 'Saisissez l’adresse e-mail de votre compte Firebase.';
      return false;
    }
    if ((normalized == 'demo' && password == 'demo123') ||
        (normalized == 'admin' && password == 'admin123') ||
        (normalized == 'tech' && password == 'tech123')) {
      userId = normalized;
      currentUser = UserProfile(
        login: normalized,
        birthday: DateTime(1998, 5, 12),
        address: '',
        postalCode: '',
        city: '',
        isSeller: normalized == 'admin',
        isTechnician: normalized == 'tech',
      );
      await _loadPersonalData();
      notifyListeners();
      return true;
    }
    final local = _localUsers[normalized];
    if (local != null && _localPasswords[normalized] == password) {
      userId = normalized;
      currentUser = local;
      await _loadPersonalData();
      notifyListeners();
      return true;
    }
    errorMessage = 'Identifiants incorrects. Essayez demo / demo123.';
    return false;
  }

  Future<bool> register({
    required String email,
    required String password,
    required bool seller,
  }) async {
    errorMessage = null;
    final normalized = email.trim().toLowerCase();
    if (_auth == null) {
      errorMessage =
          'Firebase n’est pas configuré. Ajoutez les paramètres client du projet pour créer un compte.';
      return false;
    }
    if (_reservedFirebaseEmails.contains(normalized)) {
      errorMessage =
          'Cette adresse est réservée. Créez ce compte dans Firebase Console.';
      return false;
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalized,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        errorMessage = 'Firebase n’a pas renvoyé de compte utilisateur.';
        return false;
      }
      final role = await _resolveFirebaseRole(user, seller: seller);
      if (role == null) {
        errorMessage = 'Ce compte a été désactivé par l’administrateur.';
        return false;
      }
      _useFirebaseUser(user, role: role);
      try {
        await _store.writeProfile(userId, {'isSeller': seller});
        await _loadPersonalData();
        if (currentUser?.isAdmin == true) await loadFirebaseAccounts();
      } catch (_) {
        // Firebase account creation must not fail because local storage did.
      }
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (error) {
      errorMessage = _authError(error.code);
      return false;
    } catch (_) {
      errorMessage = 'Création du compte Firebase impossible. Réessayez.';
      return false;
    }
  }

  Future<void> _loadPersonalData() async {
    await _catalogLoaded;
    await _syncSharedCatalog();
    await _cartWriteQueue;
    await _recentWriteQueue;
    final profile = await _store.readProfile(userId);
    if (profile != null) _applyProfile(profile);
    cart.clear();
    _cartQuantities.clear();
    favorites.clear();
    _recentlyViewedIds.clear();
    if (currentUser?.isAdmin == true) {
      await _store.writeCart(userId, [], {});
      await _store.writeFavorites(userId, {});
      await _store.writeRecentlyViewed(userId, []);
    } else {
      final savedCart = await _store.readCart(userId);
      var remainingItems = maxOrderItems;
      for (final entry in savedCart) {
        if (remainingItems == 0) break;
        final savedProduct = entry.$1;
        final product = clothes.firstWhere(
          (item) => item.id == savedProduct.id,
          orElse: () => savedProduct,
        );
        final quantity = entry.$2.clamp(1, remainingItems).toInt();
        cart.add(product);
        _cartQuantities[product.id] = quantity;
        remainingItems -= quantity;
      }
      favorites.addAll(await _store.readFavorites(userId));
      _recentlyViewedIds.addAll(await _store.readRecentlyViewed(userId));
    }
    orders
      ..clear()
      ..addAll(await _store.readOrders(userId));
    if (currentUser?.isSeller == true || currentUser?.isTechnician == true) {
      orders
        ..clear()
        ..addAll(await _store.readAllLocalOrders());
    }
  }

  void _applyProfile(Map<String, dynamic> profile) {
    final user = currentUser;
    if (user == null) return;
    user.address = profile['address'] as String? ?? user.address;
    user.postalCode = profile['postalCode'] as String? ?? user.postalCode;
    user.city = profile['city'] as String? ?? user.city;
    user.birthday =
        DateTime.tryParse(profile['birthday'] as String? ?? '') ??
        user.birthday;
  }

  void logout() {
    final auth = _auth;
    if (auth != null && auth.currentUser != null) {
      unawaited(auth.signOut().catchError((Object _) {}));
    }
    currentUser = null;
    cart.clear();
    _cartQuantities.clear();
    favorites.clear();
    _recentlyViewedIds.clear();
    orders.clear();
    notifyListeners();
  }

  void _useFirebaseUser(User user, {required String role}) {
    final email = (user.email ?? '').trim().toLowerCase();
    userId = user.uid;
    currentUser = UserProfile(
      login: user.displayName ?? user.email?.split('@').first ?? 'Client',
      email: email,
      birthday: DateTime(2000),
      address: '',
      postalCode: '',
      city: '',
      isSeller: role == 'seller',
      isTechnician: role == 'admin',
    );
  }

  Future<void> _restoreSignedInUser() async {
    final user = _auth?.currentUser;
    if (user == null) return;
    try {
      final role = await _resolveFirebaseRole(user, seller: false);
      if (role == null) {
        currentUser = null;
        notifyListeners();
        return;
      }
      _useFirebaseUser(user, role: role);
      await _loadPersonalData();
      if (currentUser?.isAdmin == true) await loadFirebaseAccounts();
      notifyListeners();
    } catch (_) {
      // Keep the restored authentication session usable if local data fails.
    }
  }

  Future<String?> _resolveFirebaseRole(
    User user, {
    required bool seller,
  }) async {
    try {
      return await FirebaseUserDirectory().ensureCurrentUser(
        user,
        seller: seller,
      );
    } on FirebaseAccountDisabledException {
      await _auth?.signOut();
      return null;
    } catch (_) {
      return _fallbackRole(user.email, seller: seller);
    }
  }

  String _fallbackRole(String? email, {required bool seller}) {
    final normalized = (email ?? '').trim().toLowerCase();
    if (normalized == 'tech@gmail.com') return 'admin';
    if (normalized == 'nike@gmail.com' || seller) return 'seller';
    return 'client';
  }

  Future<void> loadFirebaseAccounts() async {
    if (currentUser?.isAdmin != true) return;
    loadingFirebaseAccounts = true;
    firebaseAccountsError = null;
    notifyListeners();
    try {
      final accounts = await FirebaseUserDirectory().listAccounts();
      firebaseAccounts
        ..clear()
        ..addAll(accounts);
    } catch (_) {
      firebaseAccountsError =
          'Impossible de charger les comptes. Vérifiez que Firestore est créé et que les règles sont publiées.';
    } finally {
      loadingFirebaseAccounts = false;
      notifyListeners();
    }
  }

  Future<bool> updateFirebaseAccountRole(
    ManagedFirebaseAccount account,
    String role,
  ) async {
    if (currentUser?.isAdmin != true || account.isAdmin) return false;
    try {
      await FirebaseUserDirectory().setRole(account.uid, role);
      final index = firebaseAccounts.indexWhere(
        (item) => item.uid == account.uid,
      );
      if (index >= 0) {
        firebaseAccounts[index] = ManagedFirebaseAccount(
          uid: account.uid,
          email: account.email,
          role: role,
          active: account.active,
        );
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setFirebaseAccountActive(
    ManagedFirebaseAccount account,
    bool active,
  ) async {
    if (currentUser?.isAdmin != true || account.isAdmin) return false;
    try {
      await FirebaseUserDirectory().setActive(account.uid, active);
      final index = firebaseAccounts.indexWhere(
        (item) => item.uid == account.uid,
      );
      if (index >= 0) {
        firebaseAccounts[index] = ManagedFirebaseAccount(
          uid: account.uid,
          email: account.email,
          role: account.role,
          active: active,
        );
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  String _authError(String code) => switch (code) {
    'invalid-email' => 'Cette adresse e-mail n’est pas valide.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Adresse e-mail ou mot de passe incorrect.',
    'email-already-in-use' => 'Cette adresse e-mail possède déjà un compte.',
    'weak-password' => 'Choisissez un mot de passe plus sûr.',
    'too-many-requests' => 'Trop de tentatives. Réessayez plus tard.',
    'network-request-failed' => 'Connexion réseau impossible.',
    'operation-not-allowed' =>
      'Activez le fournisseur E-mail/Mot de passe dans Firebase Console.',
    _ => 'Authentification Firebase impossible ($code).',
  };

  void updateProfile({
    required String address,
    required String postalCode,
    required String city,
    required DateTime birthday,
  }) {
    final user = currentUser;
    if (user == null) return;
    user.address = address;
    user.postalCode = postalCode;
    user.city = city;
    user.birthday = birthday;
    final profile = <String, Object?>{
      'address': address,
      'postalCode': postalCode,
      'city': city,
      'birthday': birthday.toIso8601String(),
    };
    unawaited(_store.writeProfile(userId, profile));
    notifyListeners();
  }

  Future<bool> addToCart(Clothing item) async {
    if (currentUser?.isAdmin == true ||
        cartItemCount >= maxOrderItems ||
        !canAddToCart(item)) {
      return false;
    }
    if (!cart.any((entry) => entry.id == item.id)) {
      cart.add(item);
      _cartQuantities[item.id] = 1;
    } else {
      _cartQuantities.update(item.id, (quantity) => quantity + 1);
    }
    notifyListeners();
    await _persistCart();
    return true;
  }

  int quantityFor(Clothing item) => _cartQuantities[item.id] ?? 0;

  bool canAddToCart(Clothing item) =>
      item.reference.isEmpty || quantityFor(item) < item.stock;

  int get cartItemCount =>
      _cartQuantities.values.fold(0, (count, quantity) => count + quantity);

  Future<bool> setCartQuantity(Clothing item, int quantity) async {
    if (currentUser?.isAdmin == true) return false;
    if (item.reference.isNotEmpty && quantity > item.stock) return false;
    if (quantity <= 0) {
      await removeFromCart(item);
      return true;
    }
    final remainingCapacity = maxOrderItems - cartItemCount + quantityFor(item);
    if (quantity > remainingCapacity) return false;
    if (!cart.any((entry) => entry.id == item.id)) cart.add(item);
    _cartQuantities[item.id] = quantity;
    notifyListeners();
    await _persistCart();
    return true;
  }

  Future<void> removeFromCart(Clothing item) async {
    cart.removeWhere((entry) => entry.id == item.id);
    _cartQuantities.remove(item.id);
    notifyListeners();
    await _persistCart();
  }

  Future<void> _persistCart() {
    final owner = userId;
    final products = List<Clothing>.of(cart);
    final quantities = Map<String, int>.of(_cartQuantities);
    _cartWriteQueue = _cartWriteQueue
        .catchError((Object _) {})
        .then((_) => _store.writeCart(owner, products, quantities))
        .catchError((Object _) {});
    return _cartWriteQueue;
  }

  void toggleFavorite(Clothing item) {
    if (currentUser?.isAdmin == true) return;
    final added = !favorites.remove(item.id);
    if (added) favorites.add(item.id);
    unawaited(_store.writeFavorites(userId, favorites));
    notifyListeners();
  }

  bool isFavorite(Clothing item) => favorites.contains(item.id);

  List<Map<String, dynamic>> reviewsFor(String productId) =>
      _reviews[productId] ?? const [];

  Future<void> loadReviews(String productId) async {
    if (_reviews.containsKey(productId)) return;
    _reviews[productId] = await _store.readReviews(productId);
    notifyListeners();
  }

  Future<void> addReview(String productId, int rating, String comment) async {
    final reviews = _reviews.putIfAbsent(productId, () => []);
    reviews.add({
      'user': currentUser?.login ?? 'Client',
      'rating': rating,
      'comment': comment,
      'date': DateTime.now().toIso8601String(),
    });
    await _store.writeReviews(productId, reviews);
    notifyListeners();
  }

  bool applyCoupon(String code) {
    if (code.trim().toUpperCase() != 'LOOM10') return false;
    appliedCoupon = 'LOOM10';
    notifyListeners();
    return true;
  }

  void removeCoupon() {
    appliedCoupon = null;
    notifyListeners();
  }

  List<Clothing> get recentlyViewed => [
    for (final id in _recentlyViewedIds)
      for (final item in clothes)
        if (item.id == id) item,
  ];

  Future<void> recordRecentlyViewed(Clothing item) async {
    if (currentUser == null ||
        currentUser?.isSeller == true ||
        currentUser?.isTechnician == true) {
      return;
    }
    _recentlyViewedIds
      ..remove(item.id)
      ..insert(0, item.id);
    if (_recentlyViewedIds.length > 10) {
      _recentlyViewedIds.removeRange(10, _recentlyViewedIds.length);
    }
    final owner = userId;
    final snapshot = List<String>.of(_recentlyViewedIds);
    _recentWriteQueue = _recentWriteQueue
        .catchError((Object _) {})
        .then((_) => _store.writeRecentlyViewed(owner, snapshot))
        .catchError((Object _) {});
    notifyListeners();
    await _recentWriteQueue;
  }

  Future<bool> addClothing(Clothing item) async {
    if (currentUser?.isSeller != true && currentUser?.isTechnician != true) {
      return false;
    }
    var imagesPersisted = true;
    try {
      imagesPersisted = await _store.writeCatalog([...clothes, item]);
    } catch (_) {
      imagesPersisted = false;
    }
    clothes.add(item);
    notifyListeners();
    final shared = await _writeSharedProduct(item);
    return _firestore != null && _auth?.currentUser != null
        ? shared
        : imagesPersisted;
  }

  Future<bool> _writeSharedProduct(Clothing item) async {
    final firestore = _firestore;
    final user = _auth?.currentUser;
    if (firestore == null || user == null) return true;
    try {
      final data = item.toJson()
        ..['sellerUid'] = user.uid
        ..['updatedAt'] = FieldValue.serverTimestamp();
      final bytes = item.imageBytes;
      if (bytes != null) {
        // A Firestore document is limited to 1 MiB. Base64 adds roughly 1/3.
        if (bytes.lengthInBytes > 700 * 1024) return false;
        data['imageBase64'] = base64Encode(bytes);
      }
      await firestore.collection('products').doc(item.id).set(data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _syncSharedCatalog() async {
    final firestore = _firestore;
    final user = _auth?.currentUser;
    if (firestore == null || user == null || _syncedCatalogUser == user.uid) {
      return;
    }
    _syncedCatalogUser = user.uid;
    try {
      final collection = firestore.collection('products');
      final snapshot = await collection.get();
      _mergeSharedProducts(snapshot.docs);
      final sharedIds = snapshot.docs.map((document) => document.id).toSet();
      // Migrate products previously saved locally by this seller so they also
      // become available to clients on other devices.
      if (currentUser?.isSeller == true) {
        for (final item in clothes.where(
          (item) =>
              int.tryParse(item.id) != null && !sharedIds.contains(item.id),
        )) {
          await _writeSharedProduct(item);
        }
      }
      _catalogSubscription?.cancel();
      _catalogSubscription = collection.snapshots().listen(
        (snapshot) => _mergeSharedProducts(snapshot.docs),
        onError: (Object _) {},
      );
    } catch (_) {
      _syncedCatalogUser = null;
    }
  }

  void _mergeSharedProducts(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    var changed = false;
    for (final document in documents) {
      try {
        final data = Map<String, dynamic>.from(document.data())
          ..['id'] = document.id;
        final product = Clothing.fromJson(data);
        final index = clothes.indexWhere((item) => item.id == product.id);
        if (index < 0) {
          clothes.add(product);
          changed = true;
        } else if (clothes[index].toJson().toString() !=
            product.toJson().toString()) {
          clothes[index] = product;
          changed = true;
        }
      } catch (_) {
        // Ignore malformed documents without hiding other catalogue items.
      }
    }
    if (changed) {
      unawaited(_store.writeCatalog(clothes));
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_catalogSubscription?.cancel());
    super.dispose();
  }

  Future<bool> updateClothing(Clothing updated) async {
    if (currentUser?.isTechnician != true) return false;
    final index = clothes.indexWhere((item) => item.id == updated.id);
    if (index < 0) return false;
    clothes[index] = updated;
    try {
      final persisted = await _store.writeCatalog(clothes);
      notifyListeners();
      return persisted;
    } catch (_) {
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeClothing(String productId) async {
    if (currentUser?.isTechnician != true) return false;
    final previousCount = clothes.length;
    clothes.removeWhere((item) => item.id == productId);
    if (clothes.length == previousCount) return false;
    try {
      final persisted = await _store.writeCatalog(clothes);
      notifyListeners();
      return persisted;
    } catch (_) {
      notifyListeners();
      return false;
    }
  }

  Future<void> checkout({
    String paymentMethod = 'Paiement Ã  la livraison',
    String customerName = '',
    String customerPhone = '',
    String deliveryAddress = '',
  }) async {
    if (currentUser?.isAdmin == true || cart.isEmpty) return;
    final orderItems = [
      for (final item in cart)
        for (var index = 0; index < quantityFor(item); index++) item,
    ];
    final order = FashionOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      userId: userId,
      items: orderItems,
      total: total * (1 - couponDiscount),
      createdAt: DateTime.now(),
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
    );
    orders.insert(0, order);
    try {
      await _store.writeOrders(userId, orders);
      final all = await _store.readAllLocalOrders();
      all.insert(0, order);
      await _store.writeAllLocalOrders(all);
    } catch (_) {
      // Keep the live session usable if local storage is temporarily unavailable.
    }
    cart.clear();
    appliedCoupon = null;
    _cartQuantities.clear();
    await _persistCart();
    notifyListeners();
  }

  void updateOrderStatus(FashionOrder order, String status) {
    if (currentUser?.isSeller != true && currentUser?.isTechnician != true) {
      return;
    }
    order.status = status;
    unawaited(_store.writeOrders(userId, orders));
    unawaited(_store.writeAllLocalOrders(orders));
    notifyListeners();
  }

  List<Clothing> get favoritesList => clothes.where(isFavorite).toList();
  List<Clothing> get recommendedForYou {
    final history = [
      ...favoritesList,
      ...orders.expand((order) => order.items),
    ];
    if (history.isEmpty) {
      return [...clothes]..sort((a, b) => b.popularity.compareTo(a.popularity));
    }
    final categoryCounts = <String, int>{};
    final styleCounts = <String, int>{};
    final colorCounts = <String, int>{};
    final brandCounts = <String, int>{};
    for (final item in history) {
      categoryCounts.update(
        item.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      styleCounts.update(item.style, (value) => value + 1, ifAbsent: () => 1);
      colorCounts.update(item.color, (value) => value + 1, ifAbsent: () => 1);
      brandCounts.update(item.brand, (value) => value + 1, ifAbsent: () => 1);
    }
    final averagePrice =
        history.fold<double>(0, (sum, item) => sum + item.price) /
        history.length;
    double score(Clothing item) =>
        (categoryCounts[item.category] ?? 0) * 8 +
        (styleCounts[item.style] ?? 0) * 5 +
        (colorCounts[item.color] ?? 0) * 3 +
        (brandCounts[item.brand] ?? 0) * 2 +
        ((item.price - averagePrice).abs() < averagePrice * .65 ? 4 : 0) +
        item.popularity * .01;

    final result = [...clothes];
    result.sort((a, b) => score(b).compareTo(score(a)));
    return result;
  }

  List<Clothing> get youMayAlsoLike {
    final anchors = [...cart, ...favoritesList];
    if (anchors.isEmpty) return recommendedForYou.skip(1).toList();
    final anchor = anchors.last;
    final result = clothes.where((item) => item.id != anchor.id).toList();
    result.sort(
      (a, b) => similarScore(b, anchor).compareTo(similarScore(a, anchor)),
    );
    return result;
  }

  double similarScore(Clothing item, Clothing anchor) =>
      (item.category == anchor.category ? 10 : 0) +
      (item.style == anchor.style ? 7 : 0) +
      (item.color == anchor.color ? 4 : 0) +
      (item.brand == anchor.brand ? 2 : 0) +
      item.popularity / 100;

  double get total =>
      cart.fold(0, (sum, item) => sum + item.price * quantityFor(item));
}
