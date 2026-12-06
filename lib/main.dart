import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/shop_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/app_screens.dart';
import 'services/local_store.dart';
import 'themes/loom_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseEnabled = false;
  final options = DefaultFirebaseOptions.currentPlatform;
  const demoMode = bool.fromEnvironment('LOOM_DEMO_MODE');
  if (!demoMode && options != null) {
    try {
      await Firebase.initializeApp(options: options);
      firebaseEnabled = true;
    } catch (_) {
      // Keep the demo login available until the client config is corrected.
    }
  }
  runApp(LoomApp(firebaseEnabled: firebaseEnabled));
}

class LoomApp extends StatelessWidget {
  const LoomApp({super.key, required this.firebaseEnabled});

  final bool firebaseEnabled;

  @override
  Widget build(BuildContext context) {
    final store = LocalStore();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ShopProvider(
            store,
            auth: firebaseEnabled ? FirebaseAuth.instance : null,
          ),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider(store)),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'LOOM FASHION',
          theme: LoomTheme.build(Brightness.light),
          darkTheme: LoomTheme.build(Brightness.dark),
          themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
          home: const AuthenticatedHome(),
        ),
      ),
    );
  }
}
