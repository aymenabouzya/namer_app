# LOOM FASHION

LOOM est une boutique de mode développée avec Flutter. Elle comprend un espace acheteur, un espace vendeur et une console d’administration.

## Sommaire

- [Prérequis](#prérequis)
- [Installation depuis Git](#installation-depuis-git)
- [Lancer LOOM en mode démo](#lancer-loom-en-mode-démo)
- [Configurer Firebase](#configurer-firebase)
- [Lancer LOOM sur Android](#lancer-loom-sur-android)
- [Comptes de démonstration](#comptes-de-démonstration)
- [Fonctionnalités réalisées](#fonctionnalités-réalisées)
- [Limites connues](#limites-connues)
- [Tests](#tests)

## Prérequis

- Flutter avec Dart **3.12 ou supérieur** (`flutter --version`).
- Git.
- Chrome si vous lancez la version Web.
- Pour Android : Android SDK configuré dans Flutter et un émulateur ou un téléphone avec le débogage USB.

Vérifiez l’installation de Flutter avec :

```sh
flutter doctor
```

## Installation depuis Git

Remplacez l’adresse d’exemple par l’URL du dépôt Git partagé :

```sh
git clone https://github.com/VOTRE-COMPTE/namer_app.git
cd namer_app
flutter pub get
```

Pour démarrer dans Chrome avec Firebase :

```sh
flutter run -d chrome
```

La configuration cliente Firebase Web de LOOM se trouve dans `lib/firebase_options.dart`. Elle contient des identifiants d’application Web, pas une clé privée de compte de service.

## Lancer LOOM en mode démo

Le mode démo désactive Firebase et utilise les comptes locaux listés plus bas. Il convient à une présentation ou à un essai local : les comptes et les données ne sont pas partagés avec Firebase.

```sh
flutter run -d chrome --dart-define=LOOM_DEMO_MODE=true
```

Sans Firebase, la création de nouveaux comptes par e-mail est désactivée. Utilisez les comptes de démonstration ci-dessous.

## Configurer Firebase

Pour utiliser les comptes Firebase et le catalogue partagé :

1. Dans Firebase Console, activez **Authentication → Méthode de connexion → Adresse e-mail/Mot de passe**.
2. Créez une base **Cloud Firestore** pour le projet `loom-ef0c7`.
3. Dans Firestore → **Règles**, publiez le contenu de `firestore.rules`.
4. Pour une version Web hébergée, ajoutez son domaine dans Authentication → Paramètres → Domaines autorisés.
5. Créez ou utilisez les comptes Firebase nécessaires. Les mots de passe des comptes Firebase ne sont pas inclus dans ce dépôt.

Les rôles associés par l’application sont `tech@gmail.com` (administrateur), `nike@gmail.com` (vendeur) et `aymen@gmail.com` (acheteur). Les comptes doivent exister dans Firebase Authentication. Les profils de rôle sont créés dans Firestore à la première connexion.

Le catalogue est partagé par la collection Firestore `products` et se met à jour dans l’application. Les photos ajoutées au catalogue sont incluses dans les documents Firestore ; les images de plus de 700 Ko ne sont pas transférées par cette méthode.

Les paniers, favoris, profils et commandes restent stockés localement sur l’appareil et ne sont pas synchronisés entre appareils. La suspension d’un utilisateur bloque sa prochaine connexion à LOOM ; la suppression définitive du compte Authentication se fait dans Firebase Console.

**Sécurité :** ne publiez jamais de clé privée de compte de service, de fichier de clé Admin SDK ou de mot de passe. L’application Flutter utilise uniquement la configuration cliente Firebase.

## Lancer LOOM sur Android

Dans Firebase Console, enregistrez une application Android avec l’identifiant de paquet `com.example.namer_app`. Récupérez ses paramètres depuis la configuration Firebase de cette application, puis lancez depuis PowerShell :

```powershell
flutter run -d <appareil> --dart-define=FIREBASE_API_KEY=<cle-api> --dart-define=FIREBASE_PROJECT_ID=loom-ef0c7 --dart-define=FIREBASE_MESSAGING_SENDER_ID=159810338637 --dart-define=FIREBASE_ANDROID_APP_ID=<app-id-android>
```

Remplacez `<appareil>`, `<cle-api>` et `<app-id-android>` par vos valeurs. L’`app-id-android` doit provenir de l’application Android Firebase ; l’ID de l’application Web ne convient pas. Si ces paramètres Android ne sont pas fournis, Firebase n’est pas initialisé sur Android et seuls les comptes locaux de démo sont disponibles.

## Comptes de démonstration

Ces identifiants fonctionnent en mode démo ou lorsque Firebase n’est pas initialisé. Ils ne sont pas des comptes Firebase :

| Identifiant | Mot de passe | Espace |
| --- | --- | --- |
| `demo` | `demo123` | Acheteur |
| `admin` | `admin123` | Vendeur |
| `tech` | `tech123` | Administrateur LOOM |

Les mots de passe ci-dessus sont destinés uniquement à une démonstration locale. Ne les utilisez pas pour des comptes réels.

## Fonctionnalités réalisées

### Acheteur

- Choix du rayon **Femme** ou **Homme** avec affichage des articles associés.
- Catalogue avec recherche par nom, marque, catégorie, couleur, matière, rayon, saison et tailles disponibles.
- Filtres par catégorie, marque, taille, couleur, style et prix, tri par nouveautés, popularité ou prix, et retrait individuel des filtres actifs.
- Fiches produit avec photo, description, marque, tailles, matière, saison, prix et stock déclaré.
- Favoris, articles consultés récemment, recommandations locales, avis et notes.
- Panier avec contrôle de quantité et limite de 30 articles par commande.
- Profil acheteur et création de commande de démonstration.

### Vendeur

- Catalogue de la boutique et accès aux commandes visibles sur l’appareil.
- Formulaire d’ajout d’article avec photo, catégorie, nom, description, marque, rayon, couleur, matière, tailles, saison, prix, stock et référence.
- Enregistrement d’un nouvel article dans Firestore lorsque Firebase et les règles sont configurés ; stockage local en mode démo.

### Administrateur LOOM

- Vue d’ensemble du catalogue, des commandes et des comptes Firebase.
- Gestion du catalogue : modification et suppression d’articles.
- Consultation des comptes Firebase, changement du rôle acheteur/vendeur et suspension de l’accès à LOOM.

### Interface

- Thèmes clair et sombre.
- Interface adaptée aux écrans larges et aux téléphones.

## Limites connues

- Les prix de démonstration et les stocks ne sont pas des offres commerciales garanties.
- Aucune analyse automatique d’image, aucun paiement réel ni assistant conversationnel ne sont configurés.
- Les commandes ne sont pas synchronisées dans Firestore ; les fonctions de gestion des commandes restent locales à l’appareil.
- Les comptes Firebase et les produits Firestore sont partagés ; les données personnelles de compte et les paniers ne le sont pas.

## Tests

Depuis la racine du projet :

```sh
flutter test
flutter analyze
```
