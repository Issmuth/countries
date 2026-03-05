import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:countries/api.dart';
import 'package:countries/favorites_cubit.dart';
import 'package:countries/favorites_storage.dart';
import 'package:countries/theme.dart';
import 'package:countries/home.dart';
import 'package:countries/favorites.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(FavoritesStorage.boxName);

  final favoritesCubit = FavoritesCubit(
    storage: FavoritesStorage(),
    api: CountriesApi(),
  );
  await favoritesCubit.loadFavorites();

  runApp(MyApp(favoritesCubit: favoritesCubit));
}

class MyApp extends StatelessWidget {
  final FavoritesCubit favoritesCubit;

  const MyApp({super.key, required this.favoritesCubit});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: favoritesCubit,
      child: MaterialApp(
        title: 'Countries',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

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
