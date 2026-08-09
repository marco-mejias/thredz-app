import 'package:flutter/material.dart';
import 'screens/wardrobe_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/communities_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargamos el archivo de secretos
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const ThredzApp());
}

// 1. Esta clase es estática (Stateless). Solo configura colores y lanza la app.
class ThredzApp extends StatelessWidget {
  const ThredzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thredz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          primary: Colors.black,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigator(),
    );
  }
}

// 2. Esta clase es dinámica (Stateful). Aquí SÍ podemos usar setState.
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

// 3. Este es el "Estado" (la memoria) de la barra de navegación.
class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0; // Memoria: en qué pestaña estamos
  final ScrollController _feedScrollController = ScrollController(); // El mando a distancia

  // La lista de pantallas
  List<Widget> get _screens => [
    FeedScreen(scrollController: _feedScrollController),
    const WardrobeScreen(),
    const CommunitiesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            if (_currentIndex == 0) {
              // Animación para subir arriba del todo
              _feedScrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
              );
            } else {
              // Cambiamos de pestaña usando setState (¡Aquí no da error!)
              setState(() {
                _currentIndex = 0;
              });
            }
          },
          child: const Text(
            'Thredz',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: _screens[_currentIndex],
      
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int newIndex) {
          // Cambiamos de pestaña usando setState
          setState(() {
            _currentIndex = newIndex;
          });
        },
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Armario',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Comunidades',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}