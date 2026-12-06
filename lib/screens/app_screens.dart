import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../models/fashion_order.dart';
import '../providers/shop_provider.dart';
import '../providers/theme_provider.dart';
import '../themes/loom_theme.dart';

Widget _workspaceFor(ShopProvider shop) {
  final user = shop.currentUser!;
  if (user.isAdmin) return const TechnicianShell();
  return user.isSeller ? const SellerShell() : const BuyerShell();
}

class AuthenticatedHome extends StatelessWidget {
  const AuthenticatedHome({super.key});

  @override
  Widget build(BuildContext context) => Consumer<ShopProvider>(
    builder: (_, shop, __) =>
        shop.currentUser == null ? const LoginScreen() : _workspaceFor(shop),
  );
}

void _logoutToLogin(BuildContext context) {
  context.read<ShopProvider>().logout();
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    final shop = context.read<ShopProvider>();
    final ok = await shop.login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      _message(context, shop.errorMessage ?? 'Connexion impossible.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff171310), Color(0xff49342b), Color(0xff211a16)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.checkroom_rounded,
                      size: 60,
                      color: LoomTheme.electric,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'LOOM FASHION',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'La mode, pensée pour vous.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _email,
                      decoration: const InputDecoration(
                        labelText: 'Adresse e-mail',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      onSubmitted: (_) => _login(),
                      decoration: const InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : _login,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.login),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('Se connecter'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Consumer<ShopProvider>(
                      builder: (_, shop, __) => Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          shop.firebaseEnabled
                              ? 'Les comptes par e-mail sont gérés par Firebase.'
                              : 'Firebase n’est pas initialisé. Vérifiez sa configuration pour créer des comptes par e-mail.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      ),
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _seller = false;
  bool _busy = false;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_email.text.trim().isEmpty || _password.text.length < 8) {
      _message(
        context,
        'Saisissez un e-mail et un mot de passe d’au moins 8 caractères.',
      );
      return;
    }
    setState(() => _busy = true);
    final shop = context.read<ShopProvider>();
    final ok = await shop.register(
      email: _email.text,
      password: _password.text,
      seller: _seller,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      _message(
        context,
        shop.errorMessage ?? 'Création de compte indisponible.',
      );
      return;
    }
    if (shop.errorMessage != null) _message(context, shop.errorMessage!);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Créer un compte')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Votre espace LOOM',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Acheteur'),
                        icon: Icon(Icons.shopping_bag_outlined),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Vendeur'),
                        icon: Icon(Icons.storefront_outlined),
                      ),
                    ],
                    selected: {_seller},
                    onSelectionChanged: (value) =>
                        setState(() => _seller = value.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Adresse e-mail',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe (8 caractères minimum)',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _create,
                    child: Text(_busy ? 'Création…' : 'Créer le compte'),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Ce compte sera créé dans Firebase Authentication.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DepartmentSelectionScreen extends StatelessWidget {
  const DepartmentSelectionScreen({required this.onSelect, super.key});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      fit: StackFit.expand,
      children: [
        Row(
          children: [
            Expanded(
              child: _DepartmentTile(
                title: 'FEMME',
                subtitle: 'Explorer la collection',
                imageUrl:
                    'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=1200&q=85',
                onTap: () => onSelect('Femme'),
              ),
            ),
            Expanded(
              child: _DepartmentTile(
                title: 'HOMME',
                subtitle: 'Explorer la collection',
                imageUrl:
                    'https://images.unsplash.com/photo-1617137968427-85924c800a22?auto=format&fit=crop&w=1200&q=85',
                onTap: () => onSelect('Homme'),
              ),
            ),
          ],
        ),
        Positioned(
          top: 18,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .34),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  child: Text(
                    'LOOM',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.2,
                      fontSize: 19,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 20,
          child: SafeArea(
            top: false,
            child: Center(
              child: Text(
                'CHOISISSEZ VOTRE COLLECTION',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .8),
                  letterSpacing: 2,
                  fontSize: constraints.maxWidth < 500 ? 9 : 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DepartmentTile extends StatelessWidget {
  const _DepartmentTile({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Material(
      color: const Color(0xff29231f),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff745d4e), Color(0xff211b17)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x12000000), Color(0x99000000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: (constraints.maxWidth * .145)
                          .clamp(26, 76)
                          .toDouble(),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .9),
                      fontSize: constraints.maxWidth < 420 ? 11 : 14,
                      letterSpacing: .4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});
  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  int _index = 0;
  String? _department;

  @override
  Widget build(BuildContext context) {
    final selectedPage = switch (_index) {
      1 => const FavoritesScreen(),
      2 => const CartScreen(),
      3 => const ProfileScreen(),
      _ => CatalogScreen(department: _department),
    };
    return Scaffold(
      appBar: _department == null
          ? null
          : AppBar(
              leading: IconButton(
                tooltip: 'Changer de collection',
                onPressed: () => setState(() => _department = null),
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
              title: Text('LOOM  /  ${_department!.toUpperCase()}'),
              actions: [
                Consumer<ShopProvider>(
                  builder: (_, shop, __) => Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('${shop.cartItemCount}'),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Changer de thème',
                  onPressed: () => context.read<ThemeProvider>().toggle(),
                  icon: const Icon(Icons.contrast),
                ),
              ],
            ),
      body: _department == null
          ? DepartmentSelectionScreen(
              onSelect: (value) => setState(() {
                _department = value;
                _index = 0;
              }),
            )
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey('$_department-$_index'),
                child: selectedPage,
              ),
            ),
      bottomNavigationBar: _department == null
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.shopping_bag_outlined),
                  selectedIcon: Icon(Icons.shopping_bag),
                  label: 'Acheter',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Favoris',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shopping_cart_outlined),
                  selectedIcon: Icon(Icons.shopping_cart),
                  label: 'Panier',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
    );
  }
}

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});
  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _index = 0;
  static const _pages = [
    CatalogScreen(sellerView: true),
    SellerOrdersScreen(),
    AddProductScreen(),
    ProfileScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _loomAppBar(context, 'LOOM // VENDEUR'),
    body: AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: _pages[_index],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) => setState(() => _index = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Catalogue',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Commandes',
        ),
        NavigationDestination(
          icon: Icon(Icons.add_box_outlined),
          selectedIcon: Icon(Icons.add_box),
          label: 'Ajouter',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class TechnicianShell extends StatefulWidget {
  const TechnicianShell({super.key});
  @override
  State<TechnicianShell> createState() => _TechnicianShellState();
}

class _TechnicianShellState extends State<TechnicianShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TechnicianDashboardScreen(
        onNavigate: (index) => setState(() => _index = index),
      ),
      TechnicianCatalogScreen(onAdd: () => setState(() => _index = 2)),
      const AddProductScreen(),
      const SellerOrdersScreen(),
      const TechnicianUsersScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LOOM // ADMIN',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            tooltip: 'Changer de thème',
            onPressed: () => context.read<ThemeProvider>().toggle(),
            icon: const Icon(Icons.contrast),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: () => _logoutToLogin(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Vue générale',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box),
            label: 'Ajouter',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Commandes',
          ),
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Comptes',
          ),
        ],
      ),
    );
  }
}

class TechnicianDashboardScreen extends StatelessWidget {
  const TechnicianDashboardScreen({required this.onNavigate, super.key});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final openOrders = shop.orders
        .where(
          (order) => order.status != 'Terminée' && order.status != 'Annulée',
        )
        .toList();
    final cards = [
      _TechnicianStatCard(
        icon: Icons.inventory_2_outlined,
        label: 'Articles',
        value: '${shop.clothes.length}',
      ),
      _TechnicianStatCard(
        icon: Icons.pending_actions_outlined,
        label: 'Commandes ouvertes',
        value: '${openOrders.length}',
      ),
      _TechnicianStatCard(
        icon: Icons.groups_outlined,
        label: 'Comptes Firebase',
        value: '${shop.firebaseAccounts.length}',
      ),
      _TechnicianStatCard(
        icon: Icons.euro_outlined,
        label: 'Volume non payé',
        value:
            '${openOrders.fold<double>(0, (sum, order) => sum + order.total).toStringAsFixed(0)} €',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Vue d’ensemble',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text('Console d’administration LOOM.'),
        const SizedBox(height: 14),
        const Card(
          child: ListTile(
            leading: Icon(Icons.storage_outlined),
            title: Text('Gestion sur cet appareil'),
            subtitle: Text(
              'Ce compte peut gérer le catalogue, les commandes et les rôles client/vendeur de LOOM.',
            ),
          ),
        ),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: cards,
        ),
        const SizedBox(height: 8),
        Text(
          'Accès rapides',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => onNavigate(1),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Gérer le catalogue'),
            ),
            OutlinedButton.icon(
              onPressed: () => onNavigate(2),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un article'),
            ),
            OutlinedButton.icon(
              onPressed: () => onNavigate(3),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Traiter les commandes'),
            ),
            OutlinedButton.icon(
              onPressed: () => onNavigate(4),
              icon: const Icon(Icons.group_outlined),
              label: const Text('Gérer les comptes'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Commandes récentes',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (shop.orders.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.inbox_outlined),
              title: Text('Aucune commande enregistrée'),
            ),
          )
        else
          ...shop.orders
              .take(3)
              .map(
                (order) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(
                      'Commande #${order.id.substring(order.id.length > 6 ? order.id.length - 6 : 0)}',
                    ),
                    subtitle: Text(
                      '${order.status} · ${order.items.length} article(s)',
                    ),
                    trailing: Text('${order.total.toStringAsFixed(2)} €'),
                  ),
                ),
              ),
      ],
    );
  }
}

class _TechnicianStatCard extends StatelessWidget {
  const _TechnicianStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

class TechnicianCatalogScreen extends StatefulWidget {
  const TechnicianCatalogScreen({required this.onAdd, super.key});
  final VoidCallback onAdd;

  @override
  State<TechnicianCatalogScreen> createState() =>
      _TechnicianCatalogScreenState();
}

class _TechnicianCatalogScreenState extends State<TechnicianCatalogScreen> {
  Future<void> _editProduct(Clothing item) async {
    final formKey = GlobalKey<FormState>();
    var editedTitle = item.title;
    var editedSize = item.size;
    var editedBrand = item.brand;
    var editedPrice = item.price.toStringAsFixed(2);
    var editedColor = item.color;
    var editedStyle = item.style;
    var editedPattern = item.pattern;
    var editedDescription = item.description;
    var editedGender = item.gender;
    final categories = <String>{
      'Haut',
      'Chemise',
      'Pantalon',
      'Veste',
      'Robe',
      'Short',
      'Chaussures',
      'Accessoire',
      item.category,
    }.toList();
    var category = item.category;
    final updated = await showDialog<Clothing>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Modifier l’article'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: item.title,
                      decoration: const InputDecoration(labelText: 'Titre'),
                      onSaved: (value) => editedTitle = value?.trim() ?? '',
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Le titre est obligatoire.'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Catégorie'),
                      items: categories
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onSaved: (value) => category = value ?? category,
                      onChanged: (value) =>
                          setDialogState(() => category = value ?? category),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: editedGender,
                      decoration: const InputDecoration(labelText: 'Rayon'),
                      items: const ['Femme', 'Homme', 'Unisexe']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onSaved: (value) => editedGender = value ?? editedGender,
                      onChanged: (value) => setDialogState(
                        () => editedGender = value ?? 'Unisexe',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.price.toStringAsFixed(2),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Prix',
                        suffixText: '€',
                      ),
                      onSaved: (value) => editedPrice = value?.trim() ?? '',
                      validator: (value) {
                        final amount = double.tryParse(
                          (value ?? '').replaceAll(',', '.'),
                        );
                        return amount == null || amount <= 0
                            ? 'Saisissez un prix supérieur à zéro.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.size,
                      decoration: const InputDecoration(labelText: 'Taille'),
                      onSaved: (value) => editedSize = value?.trim() ?? '',
                    ),
                    TextFormField(
                      initialValue: item.brand,
                      decoration: const InputDecoration(labelText: 'Marque'),
                      onSaved: (value) => editedBrand = value?.trim() ?? '',
                    ),
                    TextFormField(
                      initialValue: item.color,
                      decoration: const InputDecoration(labelText: 'Couleur'),
                      onSaved: (value) => editedColor = value?.trim() ?? '',
                    ),
                    TextFormField(
                      initialValue: item.style,
                      decoration: const InputDecoration(labelText: 'Style'),
                      onSaved: (value) => editedStyle = value?.trim() ?? '',
                    ),
                    TextFormField(
                      initialValue: item.pattern,
                      decoration: const InputDecoration(labelText: 'Motif'),
                      onSaved: (value) => editedPattern = value?.trim() ?? '',
                    ),
                    TextFormField(
                      initialValue: item.description,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      onSaved: (value) =>
                          editedDescription = value?.trim() ?? '',
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                formKey.currentState!.save();
                Navigator.pop(
                  dialogContext,
                  Clothing(
                    id: item.id,
                    title: editedTitle,
                    category: category,
                    size: editedSize.isEmpty ? 'Unique' : editedSize,
                    brand: editedBrand.isEmpty ? 'LOOM' : editedBrand,
                    price: double.parse(editedPrice.replaceAll(',', '.')),
                    imageUrl: item.imageUrl,
                    imageBytes: item.imageBytes,
                    color: editedColor.isEmpty ? 'Non précisée' : editedColor,
                    style: editedStyle.isEmpty ? 'Casual' : editedStyle,
                    pattern: editedPattern.isEmpty ? 'Uni' : editedPattern,
                    description: editedDescription,
                    gender: editedGender,
                    material: item.material,
                    season: item.season,
                    stock: item.stock,
                    reference: item.reference,
                    availableSizes: item.availableSizes,
                    popularity: item.popularity,
                    createdAt: item.createdAt,
                  ),
                );
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (updated == null || !mounted) return;
    final saved = await context.read<ShopProvider>().updateClothing(updated);
    if (mounted) {
      _message(
        context,
        saved
            ? 'Article modifié et enregistré.'
            : 'Article modifié, mais son enregistrement local a échoué.',
      );
    }
  }

  Future<void> _deleteProduct(Clothing item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer l’article ?'),
        content: Text('« ${item.title} » sera retiré du catalogue local.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final saved = await context.read<ShopProvider>().removeClothing(item.id);
    if (mounted) {
      _message(
        context,
        saved
            ? 'Article supprimé du catalogue.'
            : 'Suppression non enregistrée.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Gestion du catalogue',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text('${shop.clothes.length} article(s) dans le catalogue local.'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: widget.onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Ajouter un article'),
        ),
        const SizedBox(height: 8),
        if (shop.clothes.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.inventory_2_outlined),
              title: Text('Catalogue vide'),
            ),
          )
        else
          ...shop.clothes.map(
            (item) => Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 54,
                    height: 58,
                    child: _ProductImage(
                      url: item.imageUrl,
                      bytes: item.imageBytes,
                    ),
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(
                  '${item.category} · ${item.size} · ${item.price.toStringAsFixed(2)} €',
                ),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Actions sur l’article',
                  onSelected: (action) {
                    if (action == 'edit') _editProduct(item);
                    if (action == 'delete') _deleteProduct(item);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Modifier')),
                    PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class TechnicianUsersScreen extends StatefulWidget {
  const TechnicianUsersScreen({super.key});

  @override
  State<TechnicianUsersScreen> createState() => _TechnicianUsersScreenState();
}

class _TechnicianUsersScreenState extends State<TechnicianUsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ShopProvider>().loadFirebaseAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final accounts = shop.firebaseAccounts;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Gestion des comptes',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Comptes Firebase'),
            subtitle: Text(
              'Modifiez le rôle ou suspendez l’accès à LOOM (effet à la prochaine connexion). La suppression définitive reste dans Firebase Console.',
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: shop.loadingFirebaseAccounts
                ? null
                : () => shop.loadFirebaseAccounts(),
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
          ),
        ),
        if (shop.loadingFirebaseAccounts)
          const Center(child: CircularProgressIndicator())
        else if (shop.firebaseAccountsError != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_off_outlined),
              title: const Text('Firestore à configurer'),
              subtitle: Text(shop.firebaseAccountsError!),
            ),
          )
        else if (accounts.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.people_outline),
              title: Text('Aucun compte inscrit dans Firestore'),
              subtitle: Text(
                'Les comptes Firebase existants apparaîtront après leur première connexion à LOOM.',
              ),
            ),
          ),
        ...accounts.map((account) {
          return Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    account.isAdmin
                        ? Icons.admin_panel_settings_outlined
                        : account.role == 'seller'
                        ? Icons.storefront_outlined
                        : Icons.person_outline,
                  ),
                  title: Text(account.email),
                  subtitle: Text(
                    '${account.roleLabel} · ${account.active ? 'Actif' : 'Suspendu'}',
                  ),
                  trailing: Chip(label: Text(account.roleLabel)),
                ),
                if (!account.isAdmin)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
                    child: Row(
                      children: [
                        const Text('Rôle'),
                        const SizedBox(width: 10),
                        DropdownButton<String>(
                          value: account.role == 'seller' ? 'seller' : 'client',
                          items: const [
                            DropdownMenuItem(
                              value: 'client',
                              child: Text('Client'),
                            ),
                            DropdownMenuItem(
                              value: 'seller',
                              child: Text('Vendeur'),
                            ),
                          ],
                          onChanged: (role) async {
                            if (role == null) return;
                            final updated = await shop
                                .updateFirebaseAccountRole(account, role);
                            if (!updated && context.mounted) {
                              _message(
                                context,
                                'Modification du rôle impossible.',
                              );
                            }
                          },
                        ),
                        const Spacer(),
                        const Text('Accès actif'),
                        Switch.adaptive(
                          value: account.active,
                          onChanged: (active) async {
                            final updated = await shop.setFirebaseAccountActive(
                              account,
                              active,
                            );
                            if (!updated && context.mounted) {
                              _message(
                                context,
                                'Modification du compte impossible.',
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

PreferredSizeWidget _loomAppBar(BuildContext context, String title) => AppBar(
  title: Text(
    title,
    style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
  ),
  actions: [
    Consumer<ShopProvider>(
      builder: (_, shop, __) => Center(
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text('${shop.cartItemCount} article(s)'),
        ),
      ),
    ),
    IconButton(
      tooltip: 'Changer de thème',
      onPressed: () => context.read<ThemeProvider>().toggle(),
      icon: const Icon(Icons.contrast),
    ),
  ],
);

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({this.sellerView = false, this.department, super.key});
  final bool sellerView;
  final String? department;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  String _category = 'Toutes';
  String _brand = 'Toutes';
  String _size = 'Toutes';
  String _color = 'Toutes';
  String _style = 'Tous';
  String _sort = 'Nouveautés';
  double _min = 0;
  double _max = 500;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    bool inDepartment(Clothing item) =>
        widget.sellerView ||
        widget.department == null ||
        item.gender == widget.department;

    final clothes = shop.clothes.where(inDepartment).toList();
    final bannerPhotoUrl = switch (widget.department) {
      'Femme' =>
        'https://images.unsplash.com/photo-1496747611176-843222e1e57c?auto=format&fit=crop&w=1400&q=85',
      'Homme' =>
        'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=1400&q=85',
      _ =>
        'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1400&q=85',
    };
    final categories = ['Toutes', ...clothes.map((x) => x.category).toSet()];
    final brands = ['Toutes', ...clothes.map((x) => x.brand).toSet()];
    final sizes = [
      'Toutes',
      ...clothes
          .expand(
            (item) =>
                item.availableSizes.isEmpty ? [item.size] : item.availableSizes,
          )
          .toSet(),
    ];
    final colors = ['Toutes', ...clothes.map((x) => x.color).toSet()];
    final styles = ['Tous', ...clothes.map((x) => x.style).toSet()];
    final query = _search.text.trim().toLowerCase();
    final searchTerms = query
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toList();
    final activeFacets = <(String, VoidCallback)>[];
    if (_search.text.trim().isNotEmpty) {
      activeFacets.add((
        'Recherche · ${_search.text.trim()}',
        () => setState(_search.clear),
      ));
    }
    if (_category != 'Toutes') {
      activeFacets.add((
        'Catégorie · $_category',
        () => setState(() => _category = 'Toutes'),
      ));
    }
    if (_brand != 'Toutes') {
      activeFacets.add((
        'Marque · $_brand',
        () => setState(() => _brand = 'Toutes'),
      ));
    }
    if (_size != 'Toutes') {
      activeFacets.add((
        'Taille · $_size',
        () => setState(() => _size = 'Toutes'),
      ));
    }
    if (_color != 'Toutes') {
      activeFacets.add((
        'Couleur · $_color',
        () => setState(() => _color = 'Toutes'),
      ));
    }
    if (_style != 'Tous') {
      activeFacets.add((
        'Style · $_style',
        () => setState(() => _style = 'Tous'),
      ));
    }
    if (_min > 0 || _max < 500) {
      activeFacets.add((
        'Prix · ${_min.round()}–${_max.round()} €',
        () => setState(() {
          _min = 0;
          _max = 500;
        }),
      ));
    }
    if (_sort != 'Nouveautés') {
      activeFacets.add((
        'Tri · $_sort',
        () => setState(() => _sort = 'Nouveautés'),
      ));
    }
    final hasActiveFilters =
        query.isNotEmpty ||
        _category != 'Toutes' ||
        _brand != 'Toutes' ||
        _size != 'Toutes' ||
        _color != 'Toutes' ||
        _style != 'Tous' ||
        _min > 0 ||
        _max < 500 ||
        _sort != 'Nouveautés';
    final items = clothes
        .where(
          (item) =>
              (searchTerms.isEmpty ||
                  searchTerms.every(
                    (term) => [
                      item.title,
                      item.brand,
                      item.category,
                      item.color,
                      item.style,
                      item.material,
                      item.gender,
                      item.season,
                      item.size,
                      ...item.availableSizes,
                    ].any((value) => value.toLowerCase().contains(term)),
                  )) &&
              (_category == 'Toutes' || item.category == _category) &&
              (_brand == 'Toutes' || item.brand == _brand) &&
              (_size == 'Toutes' ||
                  (item.availableSizes.isEmpty
                      ? item.size == _size
                      : item.availableSizes.contains(_size))) &&
              (_color == 'Toutes' || item.color == _color) &&
              (_style == 'Tous' || item.style == _style) &&
              item.price >= _min &&
              item.price <= _max,
        )
        .toList();
    switch (_sort) {
      case 'Prix croissant':
        items.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Prix décroissant':
        items.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Popularité':
        items.sort((a, b) => b.popularity.compareTo(a.popularity));
        break;
      default:
        items.sort(
          (a, b) => (b.createdAt ?? DateTime(2026)).compareTo(
            a.createdAt ?? DateTime(2026),
          ),
        );
    }
    final recommended = shop.recommendedForYou.where(inDepartment).toList();
    final complementary = shop.youMayAlsoLike.where(inDepartment).toList();
    final recentlyViewed = shop.recentlyViewed.where(inDepartment).toList();
    final trending = [...clothes]
      ..sort((a, b) => b.popularity.compareTo(a.popularity));
    final latest = [...clothes]
      ..sort(
        (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
          a.createdAt ?? DateTime(2000),
        ),
      );
    final budget = [...clothes]..sort((a, b) => a.price.compareTo(b.price));
    return CustomScrollView(
      key: const ValueKey('catalog'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: SizedBox(
                    height: 238,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          bannerPhotoUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          errorBuilder: (_, __, ___) => const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xff8f6752), Color(0xff372720)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xdd15110f),
                                Color(0x6615110f),
                                Color(0x1015110f),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .34),
                                  ),
                                ),
                                child: const Text(
                                  'LA SÉLECTION LOOM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    letterSpacing: 1.8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Le style\nà votre image.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  height: 1.04,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.7,
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                'Les pièces qui font la différence.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .88),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  key: const ValueKey('catalogSearch'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une pièce, une marque, une couleur…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_search.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Effacer la recherche',
                            onPressed: () => setState(_search.clear),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: categories
                        .map(
                          (value) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(value),
                              selected: _category == value,
                              onSelected: (_) =>
                                  setState(() => _category = value),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 2),
                  child: Text(
                    'Catalogue de démonstration : photos d’illustration, marques, prix et stocks non officiels.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    leading: const Icon(Icons.tune_rounded),
                    title: const Text('Filtres et tri'),
                    subtitle: Text(
                      hasActiveFilters
                          ? 'Filtres appliqués'
                          : 'Marque, taille, couleur, style et prix',
                    ),
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _dropdown(
                            'Marque',
                            _brand,
                            brands,
                            (v) => setState(() => _brand = v),
                          ),
                          _dropdown(
                            'Taille',
                            _size,
                            sizes,
                            (v) => setState(() => _size = v),
                          ),
                          _dropdown(
                            'Couleur',
                            _color,
                            colors,
                            (v) => setState(() => _color = v),
                          ),
                          _dropdown(
                            'Style',
                            _style,
                            styles,
                            (v) => setState(() => _style = v),
                          ),
                          SizedBox(
                            width: 220,
                            child: DropdownButtonFormField<String>(
                              initialValue: _sort,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Trier',
                              ),
                              items:
                                  const [
                                        'Nouveautés',
                                        'Popularité',
                                        'Prix croissant',
                                        'Prix décroissant',
                                      ]
                                      .map(
                                        (v) => DropdownMenuItem(
                                          value: v,
                                          child: Text(v),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (v) =>
                                  setState(() => _sort = v ?? 'Nouveautés'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Budget · ${_min.round()} € – ${_max.round()} €',
                        ),
                      ),
                      RangeSlider(
                        values: RangeValues(_min, _max),
                        min: 0,
                        max: 500,
                        divisions: 50,
                        onChanged: (v) => setState(() {
                          _min = v.start;
                          _max = v.end;
                        }),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${items.length} article(s)  ·  ${_sort.toLowerCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (activeFacets.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: activeFacets
                          .map(
                            (facet) => InputChip(
                              label: Text(facet.$1),
                              onDeleted: facet.$2,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                if (hasActiveFilters)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => setState(() {
                        _search.clear();
                        _category = 'Toutes';
                        _brand = 'Toutes';
                        _size = 'Toutes';
                        _color = 'Toutes';
                        _style = 'Tous';
                        _sort = 'Nouveautés';
                        _min = 0;
                        _max = 500;
                      }),
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      label: const Text('Effacer les filtres'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!widget.sellerView && recentlyViewed.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'Consultés récemment',
              items: recentlyViewed,
            ),
          ),
        if (!widget.sellerView && clothes.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'Pour vous',
              items: recommended.take(5).toList(),
            ),
          ),
        if (!widget.sellerView && clothes.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'À découvrir aussi',
              items: complementary.take(5).toList(),
            ),
          ),
        if (!widget.sellerView && clothes.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'Tendances LOOM',
              items: trending.take(5).toList(),
            ),
          ),
        if (!widget.sellerView && clothes.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'Nouveautés',
              items: latest.take(5).toList(),
            ),
          ),
        if (!widget.sellerView && budget.isNotEmpty)
          SliverToBoxAdapter(
            child: _RecommendationStrip(
              title: 'Petit prix',
              items: budget.take(5).toList(),
            ),
          ),
        if (items.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucun vêtement ne correspond à ces filtres.'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, i) =>
                    ProductCard(item: items[i], sellerView: widget.sellerView),
                childCount: items.length,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                childAspectRatio: .67,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
            ),
          ),
      ],
    );
  }
}

Widget _dropdown(
  String label,
  String current,
  List<String> items,
  ValueChanged<String> changed,
) => SizedBox(
  width: 160,
  child: DropdownButtonFormField<String>(
    initialValue: current,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: items
        .map(
          (v) => DropdownMenuItem(
            value: v,
            child: Text(v, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: (v) {
      if (v != null) changed(v);
    },
  ),
);

class _RecommendationStrip extends StatelessWidget {
  const _RecommendationStrip({required this.title, required this.items});
  final String title;
  final List<Clothing> items;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 0, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 195,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, index) {
              final item = items[index];
              return SizedBox(
                width: 145,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openProduct(context, item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _ProductImage(
                            url: item.imageUrl,
                            bytes: item.imageBytes,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${item.price.toStringAsFixed(2)} €',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

void _openProduct(BuildContext context, Clothing item, {bool track = true}) {
  if (track) {
    unawaited(context.read<ShopProvider>().recordRecentlyViewed(item));
  }
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ProductDetailScreen(item: item)),
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard({required this.item, this.sellerView = false, super.key});
  final Clothing item;
  final bool sellerView;
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openProduct(context, item, track: !sellerView),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductImage(url: item.imageUrl, bytes: item.imageBytes),
                  Positioned(left: 10, top: 10, child: _pill(item.category)),
                  if (!sellerView &&
                      item.reference.isNotEmpty &&
                      item.stock == 0)
                    Positioned(left: 10, bottom: 10, child: _pill('ÉPUISÉ')),
                  if (!sellerView)
                    Positioned(
                      right: 9,
                      top: 9,
                      child: IconButton.filledTonal(
                        onPressed: () => shop.toggleFavorite(item),
                        tooltip: 'Favoris',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: .94),
                          foregroundColor: shop.isFavorite(item)
                              ? const Color(0xffb94e48)
                              : const Color(0xff25211e),
                        ),
                        icon: Icon(
                          shop.isFavorite(item)
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.brand.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 10,
                      letterSpacing: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (item.availableSizes.isNotEmpty && !sellerView)
                    Text(
                      'Tailles ${item.availableSizes.join(' · ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (sellerView && item.reference.isNotEmpty)
                    Text(
                      'Stock : ${item.stock}  ·  ${item.reference}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.price.toStringAsFixed(2)} €',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!sellerView)
                        SizedBox(
                          width: 34,
                          height: 34,
                          child: IconButton.filled(
                            padding: EdgeInsets.zero,
                            tooltip: 'Ajouter au panier',
                            onPressed: shop.canAddToCart(item)
                                ? () async {
                                    final added = await shop.addToCart(item);
                                    if (context.mounted) {
                                      _message(
                                        context,
                                        added
                                            ? 'Ajouté au panier.'
                                            : item.reference.isNotEmpty &&
                                                  item.stock <=
                                                      shop.quantityFor(item)
                                            ? 'Stock disponible épuisé.'
                                            : 'Le panier est limité à 30 articles par commande.',
                                      );
                                    }
                                  }
                                : null,
                            icon: Icon(
                              shop.canAddToCart(item)
                                  ? Icons.add
                                  : Icons.remove_shopping_cart_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _pill(String text) => DecoratedBox(
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(18),
  ),
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Text(
      text,
      style: const TextStyle(
        color: Color(0xff28201b),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  ),
);

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url, this.bytes});
  final String url;
  final Uint8List? bytes;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: bytes != null
        ? Image.memory(bytes!, fit: BoxFit.cover)
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xffe8e0d7),
              child: Center(
                child: Icon(
                  Icons.checkroom,
                  size: 50,
                  color: LoomTheme.electric,
                ),
              ),
            ),
          ),
  );
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({required this.item, super.key});
  final Clothing item;
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final quantity = shop.quantityFor(item);
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du vêtement')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 380,
              child: _ProductImage(url: item.imageUrl, bytes: item.imageBytes),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            item.title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(item.brand, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('Catégorie · ${item.category}')),
              Chip(
                label: Text(
                  item.availableSizes.isEmpty
                      ? 'Taille · ${item.size}'
                      : 'Tailles · ${item.availableSizes.join(' · ')}',
                ),
              ),
              Chip(label: Text('Couleur · ${item.color}')),
              Chip(label: Text('Style · ${item.style}')),
              Chip(label: Text('Motif · ${item.pattern}')),
              if (item.material.isNotEmpty)
                Chip(label: Text('Matière · ${item.material}')),
              if (item.season.isNotEmpty)
                Chip(label: Text('Saison · ${item.season}')),
            ],
          ),
          if (item.reference.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                item.stock > 0
                    ? Icons.inventory_2_outlined
                    : Icons.remove_shopping_cart_outlined,
              ),
              title: Text(
                item.stock > 0
                    ? 'Stock déclaré · ${item.stock}'
                    : 'Rupture de stock',
              ),
              subtitle: Text('Référence · ${item.reference}'),
            ),
          if (item.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(item.description),
            ),
          const SizedBox(height: 8),
          Text(
            '${item.price.toStringAsFixed(2)} €',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storefront_outlined),
            title: Text('Boutique ${item.brand}'),
            subtitle: const Text('Profil vendeur · catalogue de la boutique'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => _BrandStoreScreen(brand: item.brand),
              ),
            ),
          ),
          _ProductReviews(item: item),
          FilledButton.icon(
            onPressed: shop.canAddToCart(item)
                ? () async {
                    final added = await shop.addToCart(item);
                    if (context.mounted) {
                      _message(
                        context,
                        added
                            ? 'Quantité mise à jour dans le panier.'
                            : item.reference.isNotEmpty &&
                                  item.stock <= shop.quantityFor(item)
                            ? 'Stock disponible épuisé.'
                            : 'Le panier est limité à 30 articles par commande.',
                      );
                    }
                  }
                : null,
            icon: Icon(
              shop.canAddToCart(item)
                  ? Icons.add_shopping_cart
                  : Icons.remove_shopping_cart_outlined,
            ),
            label: Text(
              !shop.canAddToCart(item)
                  ? 'Rupture de stock'
                  : quantity == 0
                  ? 'Ajouter au panier'
                  : 'Ajouter une unité · $quantity déjà au panier',
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => shop.toggleFavorite(item),
            icon: Icon(
              shop.isFavorite(item) ? Icons.favorite : Icons.favorite_border,
            ),
            label: Text(
              shop.isFavorite(item)
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandStoreScreen extends StatelessWidget {
  const _BrandStoreScreen({required this.brand});
  final String brand;

  @override
  Widget build(BuildContext context) {
    final items = context
        .watch<ShopProvider>()
        .clothes
        .where((item) => item.brand == brand)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('Boutique $brand')),
      body: items.isEmpty
          ? const Center(child: Text('Aucun article dans cette boutique.'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                childAspectRatio: .67,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, index) => ProductCard(item: items[index]),
            ),
    );
  }
}

class _ProductReviews extends StatefulWidget {
  const _ProductReviews({required this.item});
  final Clothing item;

  @override
  State<_ProductReviews> createState() => _ProductReviewsState();
}

class _ProductReviewsState extends State<_ProductReviews> {
  final _comment = TextEditingController();
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ShopProvider>().loadReviews(widget.item.id);
    });
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final reviews = shop.reviewsFor(widget.item.id);
    final average = reviews.isEmpty
        ? 0.0
        : reviews.fold<int>(
                0,
                (sum, review) => sum + (review['rating'] as int),
              ) /
              reviews.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reviews.isEmpty
              ? 'Avis clients'
              : 'Avis clients · ${average.toStringAsFixed(1)} ★ (${reviews.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        for (final review in reviews)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${review['user']} · ${review['rating']} ★'),
            subtitle: Text(review['comment'] as String),
          ),
        DropdownButtonFormField<int>(
          initialValue: _rating,
          decoration: const InputDecoration(labelText: 'Votre note'),
          items: [1, 2, 3, 4, 5]
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text('$value ★')),
              )
              .toList(),
          onChanged: (value) => setState(() => _rating = value ?? 5),
        ),
        TextField(
          controller: _comment,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Votre commentaire'),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () async {
              if (_comment.text.trim().isEmpty) {
                _message(context, 'Écrivez un commentaire avant de publier.');
                return;
              }
              await context.read<ShopProvider>().addReview(
                widget.item.id,
                _rating,
                _comment.text.trim(),
              );
              _comment.clear();
              if (mounted) _message(context, 'Votre avis a été publié.');
            },
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Publier un avis'),
          ),
        ),
      ],
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) => _ProductListScreen(
    title: 'Mes favoris',
    items: context.watch<ShopProvider>().favoritesList,
  );
}

class _ProductListScreen extends StatelessWidget {
  const _ProductListScreen({required this.title, required this.items});
  final String title;
  final List<Clothing> items;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      if (items.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('Aucun article ici pour le moment.')),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) => ProductCard(item: items[i]),
              childCount: items.length,
            ),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              childAspectRatio: .7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
          ),
        ),
    ],
  );
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _checkoutBusy = false;
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _startCheckout() async {
    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _CheckoutDetailsDialog(),
    );
    if (details == null || !mounted) return;
    setState(() => _checkoutBusy = true);
    try {
      await context.read<ShopProvider>().checkout(
        paymentMethod: details['paymentMethod']!,
        customerName: details['customerName']!,
        customerPhone: details['customerPhone']!,
        deliveryAddress: details['deliveryAddress']!,
      );
      if (mounted) {
        _message(context, 'Commande enregistrée avec vos coordonnées.');
      }
    } catch (_) {
      if (mounted)
        _message(context, 'Impossible d’enregistrer cette commande.');
    } finally {
      if (mounted) setState(() => _checkoutBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Mon panier',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (shop.cart.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('Votre panier est vide.')),
          ),
        ...shop.cart.map(
          (item) => Card(
            child: ListTile(
              leading: SizedBox(
                width: 54,
                height: 54,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _ProductImage(
                    url: item.imageUrl,
                    bytes: item.imageBytes,
                  ),
                ),
              ),
              title: Text(item.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item.size} · ${item.price.toStringAsFixed(2)} € / unité',
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Diminuer la quantité',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => shop.setCartQuantity(
                          item,
                          shop.quantityFor(item) - 1,
                        ),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${shop.quantityFor(item)}'),
                      IconButton(
                        tooltip: 'Augmenter la quantité',
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          final added = await shop.addToCart(item);
                          if (!added && context.mounted) {
                            _message(
                              context,
                              'Le panier est limité à 30 articles par commande.',
                            );
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      const Spacer(),
                      Text(
                        '${(item.price * shop.quantityFor(item)).toStringAsFixed(2)} €',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: 'Retirer',
                onPressed: () => shop.removeFromCart(item),
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        ),
        const Divider(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              '${shop.total.toStringAsFixed(2)} €',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _couponController,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'Code promotionnel',
            hintText: 'LOOM10',
            suffixIcon: TextButton(
              onPressed: () {
                final applied = shop.applyCoupon(_couponController.text);
                _message(
                  context,
                  applied
                      ? 'Code LOOM10 appliqué : -10 %.'
                      : 'Code invalide. Essayez LOOM10.',
                );
              },
              child: const Text('Appliquer'),
            ),
          ),
        ),
        if (shop.couponDiscount > 0)
          Text(
            'Code LOOM10 : -10 % · total ${(shop.total * .9).toStringAsFixed(2)} €',
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: shop.cart.isEmpty || _checkoutBusy ? null : _startCheckout,
          icon: const Icon(Icons.receipt_long),
          label: Text(
            _checkoutBusy ? 'Enregistrement…' : 'Confirmer la commande',
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Historique',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        ...shop.orders.map((order) => _OrderCard(order: order)),
      ],
    );
  }
}

class _CheckoutDetailsDialog extends StatefulWidget {
  const _CheckoutDetailsDialog();

  @override
  State<_CheckoutDetailsDialog> createState() => _CheckoutDetailsDialogState();
}

class _CheckoutDetailsDialogState extends State<_CheckoutDetailsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String? _paymentMethod;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Finaliser la commande'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('Carte bancaire'),
              value: 'Carte bancaire',
              groupValue: _paymentMethod,
              onChanged: (value) => setState(() => _paymentMethod = value),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('Paiement à la livraison'),
              value: 'Paiement à la livraison',
              groupValue: _paymentMethod,
              onChanged: (value) => setState(() => _paymentMethod = value),
            ),
            if (_paymentMethod != null) ...[
              if (_paymentMethod == 'Carte bancaire')
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Le paiement par carte sera disponible après configuration du prestataire de paiement. Aucune donnée bancaire ne sera demandée ici.',
                  ),
                ),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nom complet'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Saisissez votre nom.'
                    : null,
              ),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Saisissez votre téléphone.'
                    : null,
              ),
              TextFormField(
                controller: _address,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Adresse de livraison',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Saisissez votre adresse.'
                    : null,
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: _paymentMethod == null
            ? null
            : () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.pop(context, {
                  'paymentMethod': _paymentMethod!,
                  'customerName': _name.text.trim(),
                  'customerPhone': _phone.text.trim(),
                  'deliveryAddress': _address.text.trim(),
                });
              },
        child: const Text('Confirmer'),
      ),
    ],
  );
}

class SellerOrdersScreen extends StatelessWidget {
  const SellerOrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopProvider>().orders;
    final openOrders = orders
        .where(
          (order) => order.status != 'Terminée' && order.status != 'Annulée',
        )
        .toList();
    final pendingTotal = openOrders.fold<double>(
      0,
      (sum, order) => sum + order.total,
    );
    final completedTotal = orders
        .where((order) => order.status == 'TerminÃ©e')
        .fold<double>(0, (sum, order) => sum + order.total);
    final productSales = <String, int>{};
    for (final order in orders) {
      for (final item in order.items) {
        productSales.update(
          item.title,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final topProduct = productSales.entries.isEmpty
        ? 'Aucune vente pour le moment'
        : (productSales.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value)))
              .first
              .key;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Commandes',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        _SellerOrderSummary(
          orderCount: openOrders.length,
          pendingTotal: pendingTotal,
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.trending_up),
                title: const Text('Chiffre des commandes terminées'),
                trailing: Text('${completedTotal.toStringAsFixed(2)} €'),
              ),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Article le plus vendu'),
                subtitle: Text(topProduct),
              ),
            ],
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.storage_outlined),
            title: Text('Commandes locales'),
            subtitle: Text('Les commandes sont enregistrées sur cet appareil.'),
          ),
        ),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: Text('Aucune commande enregistrée.')),
          ),
        ...orders.map((order) => _OrderCard(order: order, seller: true)),
      ],
    );
  }
}

class _SellerOrderSummary extends StatelessWidget {
  const _SellerOrderSummary({
    required this.orderCount,
    required this.pendingTotal,
  });

  final int orderCount;
  final double pendingTotal;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$orderCount',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text('Commandes à traiter'),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${pendingTotal.toStringAsFixed(2)} €',
                  textAlign: TextAlign.end,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Text(
                  'Volume des commandes · non payé',
                  textAlign: TextAlign.end,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, this.seller = false});
  final FashionOrder order;
  final bool seller;
  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      title: Text(
        'Commande #${order.id.substring(order.id.length > 6 ? order.id.length - 6 : 0)}',
      ),
      subtitle: Text(
        '${order.status} · ${order.total.toStringAsFixed(2)} € · ${order.paymentStatus}',
      ),
      children: [
        ListTile(
          leading: const Icon(Icons.payment_outlined),
          title: Text(order.paymentMethod),
          subtitle: Text(
            '${order.customerName} · ${order.customerPhone}\n${order.deliveryAddress}',
          ),
        ),
        ..._groupOrderItems(order.items).map(
          (line) => ListTile(
            title: Text('${line.$1.title} × ${line.$2}'),
            subtitle: Text(
              '${line.$1.size} · ${(line.$1.price * line.$2).toStringAsFixed(2)} €',
            ),
          ),
        ),
        if (seller)
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              initialValue: order.status,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Statut de la commande',
              ),
              items: const [
                'À confirmer',
                'Préparation',
                'Expédiée',
                'Terminée',
                'Annulée',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) {
                if (v != null) {
                  context.read<ShopProvider>().updateOrderStatus(order, v);
                }
              },
            ),
          ),
      ],
    ),
  );
}

List<(Clothing, int)> _groupOrderItems(List<Clothing> items) {
  final grouped = <String, (Clothing, int)>{};
  for (final item in items) {
    final existing = grouped[item.id];
    grouped[item.id] = (item, (existing?.$2 ?? 0) + 1);
  }
  return grouped.values.toList();
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _address;
  late final TextEditingController _postal;
  late final TextEditingController _city;
  late DateTime _birthday;
  @override
  void initState() {
    super.initState();
    final user = context.read<ShopProvider>().currentUser!;
    _address = TextEditingController(text: user.address);
    _postal = TextEditingController(text: user.postalCode);
    _city = TextEditingController(text: user.city);
    _birthday = user.birthday;
  }

  @override
  void dispose() {
    _address.dispose();
    _postal.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final user = shop.currentUser!;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Mon profil',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Chip(
          avatar: Icon(user.isSeller ? Icons.storefront : Icons.shopping_bag),
          label: Text(user.isSeller ? 'Compte vendeur' : 'Compte acheteur'),
        ),
        if (user.isSeller)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              key: const ValueKey('profileAddGarment'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('Ajouter un vêtement')),
                    body: const AddProductScreen(),
                  ),
                ),
              ),
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Ajouter un vêtement'),
            ),
          ),
        if (user.email.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(user.email),
          ),
        TextFormField(
          readOnly: true,
          initialValue: user.login,
          decoration: const InputDecoration(labelText: 'Compte'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: ValueKey('profilePassword'),
          readOnly: true,
          initialValue: '••••••••',
          decoration: InputDecoration(labelText: 'Mot de passe'),
        ),
        const SizedBox(height: 10),
        ListTile(
          title: const Text('Anniversaire'),
          subtitle: Text(
            '${_birthday.day.toString().padLeft(2, '0')}/${_birthday.month.toString().padLeft(2, '0')}/${_birthday.year}',
          ),
          trailing: const Icon(Icons.edit_calendar),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime(1920),
              lastDate: DateTime.now(),
              initialDate: _birthday,
            );
            if (date != null) setState(() => _birthday = date);
          },
        ),
        TextField(
          controller: _address,
          decoration: const InputDecoration(labelText: 'Adresse'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _postal,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Code postal'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _city,
          decoration: const InputDecoration(labelText: 'Ville'),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () {
            shop.updateProfile(
              address: _address.text,
              postalCode: _postal.text,
              city: _city.text,
              birthday: _birthday,
            );
            _message(context, 'Profil mis à jour.');
          },
          icon: const Icon(Icons.save_outlined),
          label: const Text('Enregistrer le profil'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            shop.logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
        ),
        const SizedBox(height: 16),
        const Text(
          'Préférences',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Consumer<ThemeProvider>(
          builder: (_, theme, __) => SwitchListTile(
            title: const Text('Mode sombre'),
            value: theme.isDark,
            onChanged: (_) => theme.toggle(),
          ),
        ),
      ],
    );
  }
}

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});
  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _picker = ImagePicker();
  final _title = TextEditingController();
  final _brand = TextEditingController();
  final _price = TextEditingController();
  final _color = TextEditingController();
  final _style = TextEditingController();
  final _pattern = TextEditingController();
  final _description = TextEditingController();
  final _material = TextEditingController();
  final _stock = TextEditingController(text: '10');
  final _reference = TextEditingController();
  final _customSize = TextEditingController();
  Uint8List? _image;
  String _category = 'Haut';
  String _gender = 'Unisexe';
  String _season = 'Toutes saisons';
  final Set<String> _selectedSizes = {};
  bool _saving = false;
  @override
  void dispose() {
    for (final c in [
      _title,
      _brand,
      _price,
      _color,
      _style,
      _pattern,
      _description,
      _material,
      _stock,
      _reference,
      _customSize,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Importer une image'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 82,
      maxWidth: 1400,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = bytes;
    });
    _message(
      context,
      'Photo ajoutée. Complétez les informations de l’article.',
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final price = double.tryParse(_price.text.replaceAll(',', '.'));
    final stock = int.tryParse(_stock.text.trim());
    if (_image == null ||
        _title.text.trim().isEmpty ||
        _description.text.trim().isEmpty ||
        _selectedSizes.isEmpty ||
        price == null ||
        price <= 0 ||
        stock == null ||
        stock < 0) {
      _message(
        context,
        'Ajoutez une photo, un nom, une description, une taille et un prix/stock valides.',
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final reference = _reference.text.trim().isEmpty
          ? 'LOOM-${id.substring(id.length - 8)}'
          : _reference.text.trim();
      final imagesPersisted = await context.read<ShopProvider>().addClothing(
        Clothing(
          id: id,
          title: _title.text.trim(),
          category: _category,
          size: _selectedSizes.first,
          availableSizes: _selectedSizes.toList(),
          brand: _brand.text.trim().isEmpty ? 'LOOM' : _brand.text.trim(),
          price: price,
          imageUrl: '',
          imageBytes: _image,
          color: _color.text.trim().isEmpty
              ? 'Non précisée'
              : _color.text.trim(),
          style: _style.text.trim().isEmpty ? 'Casual' : _style.text.trim(),
          pattern: _pattern.text.trim().isEmpty ? 'Uni' : _pattern.text.trim(),
          description: _description.text.trim(),
          gender: _gender,
          material: _material.text.trim(),
          season: _season,
          stock: stock,
          reference: reference,
          createdAt: DateTime.now(),
        ),
      );
      if (mounted) {
        setState(() {
          _title.clear();
          _brand.clear();
          _price.clear();
          _color.clear();
          _style.clear();
          _pattern.clear();
          _description.clear();
          _material.clear();
          _stock.text = '10';
          _reference.clear();
          _customSize.clear();
          _image = null;
          _category = 'Haut';
          _gender = 'Unisexe';
          _season = 'Toutes saisons';
          _selectedSizes.clear();
        });
        _message(
          context,
          imagesPersisted
              ? context.read<ShopProvider>().firebaseEnabled
                    ? 'Article enregistré et partagé dans le catalogue Firebase.'
                    : 'Article enregistré dans le catalogue local sur cet appareil.'
              : context.read<ShopProvider>().firebaseEnabled
              ? 'Article enregistré localement, mais son partage Firebase ou la sauvegarde de sa photo a échoué.'
              : 'Article ajouté, mais la photo n’a pas pu être conservée. Libérez de l’espace et réessayez.',
        );
      }
    } catch (_) {
      if (mounted) {
        _message(
          context,
          'Enregistrement impossible. Vérifiez les informations et l’espace disponible.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _heading(String number, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 6),
    child: Row(
      children: [
        Text(number, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _photoPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading('01', 'Visuel du produit'),
      Container(
        height: 310,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: _image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 34,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  const Text('Ajouter une image'),
                  const SizedBox(height: 4),
                  Text(
                    'Photo principale du vêtement',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _saving ? null : _chooseImage,
                    child: const Text('Choisir un fichier'),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(_image!, fit: BoxFit.cover),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: FilledButton.tonalIcon(
                      onPressed: _saving ? null : _chooseImage,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Changer'),
                    ),
                  ),
                ],
              ),
      ),
      const SizedBox(height: 10),
      Card(
        margin: EdgeInsets.zero,
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'La catégorie est choisie manuellement. Utilisez une photo nette du vêtement, bien éclairée et cadrée sur la pièce.',
          ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CONSEILS PHOTO',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              const Text('✓  Photographiez le vêtement dans un bon éclairage.'),
              const Text('✓  Montrez la pièce entière et évitez les plis.'),
              const Text('✓  Choisissez une image nette, sans filtre.'),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _identityFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading('02', 'Identité du produit'),
      DropdownButtonFormField<String>(
        initialValue: _category,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Catégorie'),
        items: const [
          'Haut',
          'Chemise',
          'Pantalon',
          'Veste',
          'Robe',
          'Short',
          'Chaussures',
          'Accessoire',
        ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => _category = v ?? 'Haut'),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _title,
        decoration: const InputDecoration(
          labelText: 'Nom du produit',
          hintText: 'Ex. Veste oversize en coton',
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _description,
        minLines: 3,
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: 'Description',
          hintText:
              'Décrivez la coupe, le style et les caractéristiques du vêtement…',
        ),
      ),
    ],
  );

  Widget _characteristicFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading('03', 'Caractéristiques'),
      LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns = constraints.maxWidth > 470;
          final fieldWidth = twoColumns
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          Widget field(Widget child) =>
              SizedBox(width: fieldWidth, child: child);
          return Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              field(
                TextField(
                  controller: _brand,
                  decoration: const InputDecoration(
                    labelText: 'Marque',
                    hintText: 'Ex. Atelier',
                  ),
                ),
              ),
              field(
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Public'),
                  items: const ['Femme', 'Homme', 'Unisexe']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v ?? 'Unisexe'),
                ),
              ),
              field(
                TextField(
                  controller: _color,
                  decoration: const InputDecoration(
                    labelText: 'Couleur',
                    hintText: 'Ex. Noir',
                  ),
                ),
              ),
              field(
                TextField(
                  controller: _material,
                  decoration: const InputDecoration(
                    labelText: 'Matière',
                    hintText: 'Ex. 100 % coton',
                  ),
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 14),
      Text(
        'Tailles disponibles',
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: 4),
      Text(
        'Sélectionnez toutes les tailles proposées pour ce produit.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: ['XS', 'S', 'M', 'L', 'XL', 'XXL', '3XL', '4XL', '5XL']
            .map(
              (size) => FilterChip(
                label: Text(size),
                selected: _selectedSizes.contains(size),
                onSelected: (selected) => setState(
                  () => selected
                      ? _selectedSizes.add(size)
                      : _selectedSizes.remove(size),
                ),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _customSize,
              onSubmitted: (_) => _addCustomSize(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.straighten),
                hintText: 'Autre taille (ex. 3XL, 38)',
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: _addCustomSize,
            child: const Text('Ajouter'),
          ),
        ],
      ),
      if (_selectedSizes.any(
        (size) => ![
          'XS',
          'S',
          'M',
          'L',
          'XL',
          'XXL',
          '3XL',
          '4XL',
          '5XL',
        ].contains(size),
      ))
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 6,
            children: _selectedSizes
                .where(
                  (size) => ![
                    'XS',
                    'S',
                    'M',
                    'L',
                    'XL',
                    'XXL',
                    '3XL',
                    '4XL',
                    '5XL',
                  ].contains(size),
                )
                .map(
                  (size) => InputChip(
                    label: Text(size),
                    onDeleted: () =>
                        setState(() => _selectedSizes.remove(size)),
                  ),
                )
                .toList(),
          ),
        ),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        initialValue: _season,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Saison'),
        items: const [
          'Toutes saisons',
          'Printemps / été',
          'Automne / hiver',
        ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => _season = v ?? 'Toutes saisons'),
      ),
    ],
  );

  void _addCustomSize() {
    final value = _customSize.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _selectedSizes.add(value);
      _customSize.clear();
    });
  }

  Widget _priceStockFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading('04', 'Prix et disponibilité'),
      LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns = constraints.maxWidth > 470;
          final fieldWidth = twoColumns
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              SizedBox(
                width: fieldWidth,
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Prix de vente',
                    suffixText: 'MAD',
                    hintText: 'Ex. 199',
                  ),
                ),
              ),
              SizedBox(
                width: fieldWidth,
                child: TextField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stock disponible',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _reference,
        decoration: const InputDecoration(
          labelText: 'Référence (optionnelle)',
          hintText: 'Vide = référence générée automatiquement',
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 820;
      final photo = _photoPanel();
      final form = Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _identityFields(),
              const SizedBox(height: 10),
              _characteristicFields(),
              const SizedBox(height: 10),
              _priceStockFields(),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: Icon(
                    _saving ? Icons.hourglass_top : Icons.arrow_forward,
                  ),
                  label: Text(
                    _saving ? 'Enregistrement…' : 'Enregistrer le produit',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Le produit sera ajouté au catalogue LOOM avec ses informations de stock.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STUDIO LOOM  /  CATALOGUE',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(letterSpacing: 1.5),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ajouter une pièce',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Créez une fiche produit complète : visuel, informations commerciales, tailles et disponibilité.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 320, child: photo),
                      const SizedBox(width: 18),
                      Expanded(child: form),
                    ],
                  )
                else
                  Column(children: [photo, const SizedBox(height: 18), form]),
              ],
            ),
          ),
        ),
      );
    },
  );
}

void _message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
