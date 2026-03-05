import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:countries/services/api.dart';
import 'package:countries/state/favorites_cubit.dart';
import 'package:countries/services/favorites_storage.dart';
import 'package:countries/utils/theme.dart';
import 'package:countries/screens/home.dart';
import 'package:countries/screens/favorites.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(FavoritesStorage.boxName);

  // Pre-load persisted favorites into memory before first frame renders
  final favoritesCubit = FavoritesCubit(
    storage: FavoritesStorage(),
    api: CountriesApi(),
  );
  await favoritesCubit.loadFavorites();

  runApp(MyApp(favoritesCubit: favoritesCubit));
}

class MyApp extends StatefulWidget {
  final FavoritesCubit favoritesCubit;

  const MyApp({super.key, required this.favoritesCubit});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.dark) {
        _themeMode = ThemeMode.light;
      } else if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else {
        final systemBrightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        _themeMode =
            systemBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.favoritesCubit,
      child: MaterialApp(
        title: 'Countries',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: MainScreen(onToggleTheme: _toggleTheme),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const MainScreen({super.key, required this.onToggleTheme});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> pages = const [HomePage(), FavoritesPage()];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Countries",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        indicatorColor: Colors.transparent,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: "Home",
            selectedIcon: Icon(
              Icons.home,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            label: "Favorites",
            selectedIcon: Icon(
              Icons.favorite,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
