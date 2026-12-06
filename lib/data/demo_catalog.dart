import '../models/clothing.dart';

/// Local demonstration catalogue. Product names and prices are illustrative;
/// this data does not represent verified stock or an official brand partnership.
const demoCatalogVersion = 8;

List<Clothing> buildDemoCatalog() {
  final originalProducts = <Clothing>[
    Clothing(
      id: 'seed-nike-sneakers',
      title: 'Sneakers sport',
      category: 'Chaussures',
      size: '42',
      brand: 'Nike',
      price: 119.90,
      color: 'Blanc',
      style: 'Sport',
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=900',
      popularity: 98,
    ),
    Clothing(
      id: 'seed-adidas-sweatshirt',
      title: 'Sweat à capuche',
      category: 'Haut',
      size: 'M',
      brand: 'Adidas',
      price: 74.90,
      color: 'Noir',
      style: 'Sport',
      imageUrl:
          'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=900',
      popularity: 92,
    ),
    Clothing(
      id: 'seed-zara-shirt',
      title: 'Chemise coupe décontractée',
      category: 'Chemise',
      size: 'M',
      brand: 'Zara',
      price: 39.95,
      color: 'Blanc',
      style: 'Minimaliste',
      imageUrl:
          'https://images.unsplash.com/photo-1603252109303-2751441dd157?w=900',
      popularity: 89,
    ),
    Clothing(
      id: 'seed-levis-jeans',
      title: 'Jean droit en denim',
      category: 'Pantalon',
      size: '42',
      brand: "Levi's",
      price: 89.00,
      color: 'Bleu',
      style: 'Casual',
      imageUrl:
          'https://images.unsplash.com/photo-1542272604-787c3835535d?w=900',
      popularity: 96,
    ),
    Clothing(
      id: 'seed-puma-running',
      title: 'Chaussures running',
      category: 'Chaussures',
      size: '41',
      brand: 'Puma',
      price: 84.90,
      color: 'Noir',
      style: 'Sport',
      imageUrl:
          'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=900',
      popularity: 85,
    ),
    Clothing(
      id: 'seed-lacoste-polo',
      title: 'Polo manches courtes',
      category: 'Haut',
      size: 'L',
      brand: 'Lacoste',
      price: 95.00,
      color: 'Vert',
      style: 'Classique',
      imageUrl:
          'https://images.unsplash.com/photo-1625910513413-5fc4f5a8b1ba?w=900',
      popularity: 87,
    ),
    Clothing(
      id: 'seed-hm-dress',
      title: 'Robe brune fluide',
      category: 'Robe',
      size: 'M',
      brand: 'H&M',
      price: 34.99,
      gender: 'Femme',
      color: 'Beige',
      style: 'Décontracté',
      imageUrl:
          'https://images.unsplash.com/photo-1705602626811-6cceda8830ff?auto=format&fit=crop&w=900&q=82',
      description:
          'Robe brune présentée seule sur cintre. Coupe fluide, manches courtes et longueur midi. Taille M.',
      popularity: 81,
    ),
    Clothing(
      id: 'seed-uniqlo-jacket',
      title: 'Veste légère',
      category: 'Veste',
      size: 'L',
      brand: 'Uniqlo',
      price: 69.90,
      color: 'Kaki',
      style: 'Minimaliste',
      imageUrl:
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=900',
      popularity: 88,
    ),
    Clothing(
      id: 'seed-newbalance-sneakers',
      title: 'Sneakers rétro',
      category: 'Chaussures',
      size: '43',
      brand: 'New Balance',
      price: 109.90,
      color: 'Gris',
      style: 'Casual',
      imageUrl:
          'https://images.unsplash.com/photo-1539185441755-769473a23570?w=900',
      popularity: 94,
    ),
    Clothing(
      id: 'seed-converse-canvas',
      title: 'Baskets en toile',
      category: 'Chaussures',
      size: '40',
      brand: 'Converse',
      price: 69.90,
      color: 'Noir',
      style: 'Casual',
      imageUrl:
          'https://images.unsplash.com/photo-1495555961986-6d4c1ecb7be3?w=900',
      popularity: 90,
    ),
    Clothing(
      id: 'seed-calvinklein-shirt',
      title: 'T-shirt coton essentiel',
      category: 'Haut',
      size: 'M',
      brand: 'Calvin Klein',
      price: 49.90,
      color: 'Noir',
      style: 'Minimaliste',
      imageUrl:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=900',
      popularity: 84,
    ),
    Clothing(
      id: 'seed-tommyhilfiger-sweater',
      title: 'Pull col rond',
      category: 'Haut',
      size: 'L',
      brand: 'Tommy Hilfiger',
      price: 99.90,
      color: 'Bleu marine',
      style: 'Classique',
      imageUrl:
          'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=900',
      popularity: 82,
    ),
    Clothing(
      id: 'seed-thenorthface-jacket',
      title: 'Veste outdoor',
      category: 'Veste',
      size: 'L',
      brand: 'The North Face',
      price: 159.00,
      color: 'Noir',
      style: 'Outdoor',
      imageUrl:
          'https://images.unsplash.com/photo-1544923246-77307dd654cb?w=900',
      popularity: 91,
    ),
    Clothing(
      id: 'seed-mango-blazer',
      title: 'Manteau gris à coupe droite',
      category: 'Manteau',
      size: 'M',
      brand: 'Mango',
      price: 89.99,
      gender: 'Femme',
      color: 'Sable',
      style: 'Élégant',
      imageUrl:
          'https://images.unsplash.com/photo-1665010534548-72105b135232?auto=format&fit=crop&w=900&q=82',
      description:
          'Manteau gris photographié seul, avec une silhouette droite et un col classique. Taille M.',
      popularity: 86,
    ),
    Clothing(
      id: 'seed-asics-running',
      title: 'Chaussures de course',
      category: 'Chaussures',
      size: '42',
      brand: 'ASICS',
      price: 129.90,
      color: 'Bleu',
      style: 'Sport',
      imageUrl:
          'https://images.unsplash.com/photo-1539185441755-769473a23570?w=900',
      popularity: 88,
    ),
    Clothing(
      id: 'seed-reebok-trainers',
      title: 'Baskets classiques',
      category: 'Chaussures',
      size: '41',
      brand: 'Reebok',
      price: 79.90,
      color: 'Blanc',
      style: 'Casual',
      imageUrl:
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=900',
      popularity: 79,
    ),
    Clothing(
      id: 'seed-bershka-cargo',
      title: 'Pantalon cargo',
      category: 'Pantalon',
      size: '40',
      brand: 'Bershka',
      price: 45.99,
      color: 'Kaki',
      style: 'Streetwear',
      imageUrl:
          'https://images.unsplash.com/photo-1517438476312-10d79c077509?w=900',
      popularity: 80,
    ),
    Clothing(
      id: 'seed-massimodutti-trousers',
      title: 'Pantalon habillé',
      category: 'Pantalon',
      size: '42',
      brand: 'Massimo Dutti',
      price: 99.95,
      color: 'Gris',
      style: 'Élégant',
      imageUrl:
          'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=900',
      popularity: 77,
    ),
  ];
  final uniqueOriginals = <Clothing>[];
  final existingPhotos = <String>{};
  for (final item in originalProducts) {
    final photoId = item.imageUrl.split('/').last.split('?').first;
    if (existingPhotos.add(photoId))
      uniqueOriginals.add(_withDemoDescription(item));
  }
  return [...uniqueOriginals, ..._buildExpandedDemoCatalog(existingPhotos)];
}

Clothing _withDemoDescription(Clothing item) {
  if (item.description.isNotEmpty) return item;
  return Clothing(
    id: item.id,
    title: item.title,
    category: item.category,
    size: item.size,
    brand: item.brand,
    price: item.price,
    imageUrl: item.imageUrl,
    imageBytes: item.imageBytes,
    color: item.color,
    style: item.style,
    pattern: item.pattern,
    description: _descriptionForDemoItem(
      category: item.category,
      size: item.size,
      gender: item.gender,
    ),
    gender: item.gender,
    popularity: item.popularity,
    createdAt: item.createdAt,
  );
}

String _descriptionForDemoItem({
  required String category,
  required String size,
  required String gender,
}) {
  final itemType = switch (category) {
    'T-shirt' || 'T-shirt sport' => 'T-shirt à manches courtes',
    'Top' || 'Haut' => 'haut à porter au quotidien',
    'Sweat' || 'Sweat sport' => 'sweat à manches longues',
    'Jean' => 'jean en denim',
    'Cargo' => 'pantalon cargo avec poches latérales',
    'Pantalon' => 'pantalon à coupe droite',
    'Veste' => 'veste à porter en couche extérieure',
    'Manteau' => 'manteau à coupe classique',
    'Chemise' => 'chemise à col et fermeture boutonnée',
    'Robe' => 'robe présentée seule, sans modèle',
    'Chaussures' => 'paire de chaussures présentée en photo produit',
    _ => category.toLowerCase(),
  };
  return '$itemType de la collection ${gender.toLowerCase()}, taille $size. '
      'Le prix affiché correspond à cette fiche de démonstration LOOM.';
}

List<Clothing> _buildExpandedDemoCatalog(Set<String> usedPhotoIds) {
  const sizes = ['XS', 'S', 'M', 'L', 'XL', '38', '40', '42', '44'];
  const photos = <String, List<String>>{
    'T-shirt': [
      'photo-1521572163474-6864f9cf17ab',
      'photo-1618354691373-d851c5c3a990',
      'photo-1503341504253-dff4815485f1',
      'photo-1490481651871-ab68de25d43d',
      'photo-1509631179647-0177331693ae',
    ],
    'Top': [
      'photo-1604898426743-ed3d1ace7bf6',
      'photo-1722310752951-4d459d28c678',
      'photo-1579664531470-ac357f8f8e2b',
      'photo-1611312449297-a69dc9c3987b',
      'photo-1773747310819-ae0ca63f5385',
    ],
    'Sweat': [
      'photo-1556821840-3a63f95609a7',
      'photo-1576566588028-4147f3842f27',
      'photo-1523381210434-271e8be1f52b',
    ],
    'Sweat sport': [
      'photo-1556821840-3a63f95609a7',
      'photo-1576566588028-4147f3842f27',
      'photo-1523381210434-271e8be1f52b',
    ],
    'Jean': [
      'photo-1542272604-787c3835535d',
      'photo-1473966968600-fa801b869a1a',
      'photo-1517438476312-10d79c077509',
    ],
    'Cargo': [
      'photo-1517438476312-10d79c077509',
      'photo-1473966968600-fa801b869a1a',
      'photo-1542272604-787c3835535d',
    ],
    'Pantalon': [
      'photo-1473966968600-fa801b869a1a',
      'photo-1542272604-787c3835535d',
      'photo-1517438476312-10d79c077509',
    ],
    'Veste': [
      'photo-1591047139829-d91aecb6caea',
      'photo-1544923246-77307dd654cb',
      'photo-1539533018447-63fcce2678e3',
      'photo-1551488831-00ddcb6c6bd3',
    ],
    'Chemise': [
      'photo-1603252109303-2751441dd157',
      'photo-1598033129183-c4f50c736f10',
      'photo-1523381210434-271e8be1f52b',
    ],
    'Robe': [
      'photo-1720320625465-c5d5d24217bc',
      'photo-1707190980880-9a857d21fda9',
      'photo-1679003503308-68201a4d4971',
      'photo-1724856605003-6a8fe56ee789',
    ],
    'Chaussures': [
      'photo-1542291026-7eec264c27ff',
      'photo-1539185441755-769473a23570',
      'photo-1549298916-b41d501d3772',
      'photo-1600185365483-26d7a4cc7519',
      'photo-1552346154-21d32810aba3',
      'photo-1608231387042-66d1773070a5',
      'photo-1560769629-975ec94e6a6f',
    ],
    'T-shirt sport': [
      'photo-1521572163474-6864f9cf17ab',
      'photo-1618354691373-d851c5c3a990',
      'photo-1503341504253-dff4815485f1',
    ],
  };

  const photoDetails = <String, Map<String, Object>>{
    'photo-1604898426743-ed3d1ace7bf6': {
      'title': 'T-shirt noir à col rond',
      'color': 'Noir',
      'price': 19.99,
      'description':
          'T-shirt noir à manches courtes et col rond, présenté seul sur cintre. Taille M.',
    },
    'photo-1722310752951-4d459d28c678': {
      'title': 'T-shirt blanc à manches courtes',
      'color': 'Blanc',
      'price': 19.99,
      'description':
          'T-shirt blanc uni à manches courtes, photographié seul sur fond clair. Taille S.',
    },
    'photo-1579664531470-ac357f8f8e2b': {
      'title': 'Chemisier blanc à manches longues',
      'color': 'Blanc',
      'price': 32.99,
      'description':
          'Chemisier blanc à manches longues, présenté seul sur cintre. Une pièce sobre pour une tenue quotidienne. Taille M.',
    },
    'photo-1611312449297-a69dc9c3987b': {
      'title': 'Pull noir en maille',
      'color': 'Noir',
      'price': 39.99,
      'description':
          'Pull noir à manches longues photographié seul sur cintre. Coupe classique, adapté aux journées fraîches. Taille L.',
    },
    'photo-1773747310819-ae0ca63f5385': {
      'title': 'Pull crème en maille',
      'color': 'Crème',
      'price': 39.99,
      'description':
          'Pull crème en maille, présenté seul sur cintre. Coupe confortable à manches longues. Taille M.',
    },
    'photo-1720320625465-c5d5d24217bc': {
      'title': 'Robe de cérémonie blanche',
      'color': 'Blanc',
      'price': 149.99,
      'description':
          'Robe blanche de cérémonie photographiée seule sur cintre. Silhouette longue et élégante. Taille M.',
    },
    'photo-1707190980880-9a857d21fda9': {
      'title': 'Robe grise sur cintre',
      'color': 'Gris',
      'price': 59.99,
      'description':
          'Robe grise photographiée seule sur cintre devant une fenêtre. Taille M.',
    },
    'photo-1679003503308-68201a4d4971': {
      'title': 'Robe de soirée vintage',
      'color': 'Beige',
      'price': 69.99,
      'description':
          'Robe de soirée présentée seule sur un mur en bois, avec une paire de chaussures assortie. Taille M.',
    },
    'photo-1724856605003-6a8fe56ee789': {
      'title': 'Robe rouge brodée',
      'color': 'Rouge',
      'price': 79.99,
      'description':
          'Robe rouge de cérémonie, présentée seule sur cintre. Détails brodés et coupe longue. Taille M.',
    },
    'flagged/photo-1585052201332-b8c0ce30972f': {
      'title': 'Robe longue verte sans manches',
      'color': 'Vert',
      'price': 54.99,
      'description':
          'Robe longue verte sans manches photographiée seule sur cintre. Taille M.',
    },
  };

  final products = <Clothing>[];
  for (final categoryEntry in photos.entries) {
    for (final imageId in categoryEntry.value) {
      if (!usedPhotoIds.add(imageId)) continue;
      final category = categoryEntry.key;
      final index = products.length;
      final details = photoDetails[imageId];
      final gender = switch (category) {
        'Top' || 'Robe' => 'Femme',
        'Chaussures' => index.isEven ? 'Femme' : 'Homme',
        _ => 'Homme',
      };
      final brand = category.contains('sport') || category == 'Chaussures'
          ? (index.isEven ? 'Nike' : 'Adidas')
          : (index.isEven ? 'Pull&Bear' : 'Bershka');
      final color = details?['color'] as String? ?? 'Voir photo';
      final size = sizes[index % sizes.length];
      final isFootwear = category == 'Chaussures';
      final basePrice = switch (brand) {
        'Nike' => isFootwear ? 109.99 : 44.99,
        'Adidas' => isFootwear ? 99.99 : 39.99,
        'Bershka' => category == 'Veste' ? 59.99 : 29.99,
        _ => category == 'Veste' ? 69.99 : 32.99,
      };
      products.add(
        Clothing(
          id: 'seed-curated-${(index + 1).toString().padLeft(3, '0')}',
          title:
              details?['title'] as String? ??
              '$brand $category · modèle ${index + 1}',
          category: category,
          size: isFootwear ? '${38 + (index % 8)}' : size,
          brand: brand,
          price:
              (details?['price'] as num?)?.toDouble() ??
              basePrice + (index % 7) * 3.5,
          imageUrl:
              'https://images.unsplash.com/$imageId?auto=format&fit=crop&w=900&q=82',
          color: color,
          style: brand == 'Nike' || brand == 'Adidas'
              ? 'Sport / Streetwear'
              : 'Casual / Streetwear',
          description:
              details?['description'] as String? ??
              _descriptionForDemoItem(
                category: category,
                size: isFootwear ? '${38 + (index % 8)}' : size,
                gender: gender,
              ),
          gender: gender,
          popularity: 50 + (index % 51),
          createdAt: DateTime(2026, 1, 1).subtract(Duration(days: index)),
        ),
      );
    }
  }

  const additionalProducts =
      <
        ({
          String imageId,
          String title,
          String category,
          String brand,
          String gender,
          String color,
          String size,
          double price,
          String description,
        })
      >[
        (
          imageId: 'flagged/photo-1585052201332-b8c0ce30972f',
          title: 'Robe longue verte sans manches',
          category: 'Robe',
          brand: 'Bershka',
          gender: 'Femme',
          color: 'Vert',
          size: 'M',
          price: 54.99,
          description:
              'Robe longue verte sans manches, photographiée seule sur cintre. Taille M.',
        ),
        (
          imageId: 'photo-1516762689617-e1cffcef479d',
          title: 'Ensemble casual en maille et denim',
          category: 'Ensemble',
          brand: 'Pull&Bear',
          gender: 'Femme',
          color: 'Multicolore',
          size: 'M',
          price: 64.99,
          description:
              'Ensemble casual présenté à plat : cardigan, jean et chaussures. La photo montre les pièces composant le look.',
        ),
        (
          imageId: 'photo-1721637296276-3816701ae7cf',
          title: 'Jean bleu à coupe droite',
          category: 'Pantalon',
          brand: 'Pull&Bear',
          gender: 'Femme',
          color: 'Bleu',
          size: '40',
          price: 44.99,
          description:
              'Jean bleu présenté à plat, avec une coupe droite et une finition denim classique. Taille 40.',
        ),
        (
          imageId: 'photo-1524282745852-a463fa495a7f',
          title: 'Chemisier clair à manches longues',
          category: 'Chemise',
          brand: 'Bershka',
          gender: 'Femme',
          color: 'Blanc',
          size: 'M',
          price: 34.99,
          description:
              'Chemisier clair à manches longues, présenté seul sur cintre. Taille M.',
        ),
        (
          imageId: 'photo-1543076447-215ad9ba6923',
          title: 'Veste en jean bleu',
          category: 'Veste',
          brand: 'Pull&Bear',
          gender: 'Femme',
          color: 'Bleu',
          size: 'M',
          price: 74.99,
          description:
              'Veste en jean bleu photographiée seule, avec col classique et fermeture boutonnée. Taille M.',
        ),
        (
          imageId: 'photo-1611312449408-fcece27cdbb7',
          title: 'Veste en jean à col contrastant',
          category: 'Veste',
          brand: 'Pull&Bear',
          gender: 'Homme',
          color: 'Bleu',
          size: 'L',
          price: 89.99,
          description:
              'Veste en jean bleue avec col contrastant et poches poitrine boutonnées. Taille L.',
        ),
        (
          imageId: 'photo-1551028719-00167b16eac5',
          title: 'Veste motard marron',
          category: 'Veste',
          brand: 'Nike',
          gender: 'Homme',
          color: 'Marron',
          size: 'L',
          price: 109.99,
          description:
              'Veste motard marron en cuir d’aspect lisse, présentée en photo produit. Taille L.',
        ),
        (
          imageId: 'photo-1600201319331-27d31ecd7850',
          title: 'Chemise blanche à col classique',
          category: 'Chemise',
          brand: 'Bershka',
          gender: 'Homme',
          color: 'Blanc',
          size: 'M',
          price: 39.99,
          description:
              'Chemise blanche à manches longues et col classique, présentée seule sur fond sombre. Taille M.',
        ),
      ];

  for (final product in additionalProducts) {
    if (!usedPhotoIds.add(product.imageId)) continue;
    final index = products.length;
    products.add(
      Clothing(
        id: 'seed-curated-${(index + 1).toString().padLeft(3, '0')}',
        title: product.title,
        category: product.category,
        size: product.size,
        brand: product.brand,
        price: product.price,
        imageUrl:
            'https://images.unsplash.com/${product.imageId}?auto=format&fit=crop&w=900&q=82',
        color: product.color,
        style: product.gender == 'Homme' ? 'Casual / Streetwear' : 'Casual',
        description: product.description,
        gender: product.gender,
        popularity: 70 + (index % 30),
        createdAt: DateTime.now().subtract(Duration(days: index)),
      ),
    );
  }
  return products;
}
