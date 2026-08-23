import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final settings = await Hive.openBox<bool>('settings');
  await Hive.openBox('cart');
  await Hive.openBox('favs');
  await Hive.openBox('orders');
  runApp(ShopEaseApp(settingsBox: settings));
}

class ShopEaseApp extends StatelessWidget {
  const ShopEaseApp({super.key, required this.settingsBox});

  final Box<bool> settingsBox;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => ThemeProvider(settingsBox)),
        ChangeNotifierProvider(
            create: (_) => CartProvider(Hive.box('cart'))),
        ChangeNotifierProvider(
            create: (_) => FavoritesProvider(Hive.box('favs'))),
        ChangeNotifierProvider(
            create: (_) => OrdersProvider(Hive.box('orders'))),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          final seed = const Color(0xFF3D5AFE);
          return MaterialApp(
            title: 'ShopEase',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: seed),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                  seedColor: seed, brightness: Brightness.dark),
            ),
            themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
