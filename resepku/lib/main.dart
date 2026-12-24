import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/pages/home_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/widgets/identity_footer.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/data/favorite_database.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin di dalam main
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsProvider();
  final favorites = FavoriteProvider(FavoriteDatabase());
  await Future.wait([settings.load(), favorites.load()]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: favorites),
        // Provider biasa: RecipeService tidak berubah, jadi tidak perlu notifyListeners
        Provider(
          create: (context) => RecipeService(),
          dispose: (context, service) => service.close(),
        ),
      ],
      child: const ResepKuApp(),
    ),
  );
}

class ResepKuApp extends StatelessWidget {
  const ResepKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: MaterialApp harus rebuild saat mode tema berubah
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      title: 'ResepKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        fontFamily: 'Poppins',
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
        fontFamily: 'Poppins',
      ),
      themeMode: themeMode,
      builder: (context, child) =>
          IdentityFooter(child: child!), // jangan dihapus
      home: const HomePage(),
    );
  }
}
