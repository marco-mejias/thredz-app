import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/login_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/communities_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const ThredzApp());
}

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
      // CAMBIO CLAVE: Ahora la pantalla de inicio es nuestro "Portero Automático"
      home: const AuthGate(), 
    );
  }
}

// --- NUEVA CLASE: EL PORTERO AUTOMÁTICO ---
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder se queda escuchando la conexión del usuario en tiempo real
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Mientras pregunta a Supabase, mostramos una pantalla de carga blanca
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Colors.black)),
          );
        }

        // Comprobamos si hay una sesión activa guardada
        final session = snapshot.hasData ? snapshot.data!.session : null;

        // Si hay sesión (hay llaves), pa' dentro. Si no, al Login.
        if (session != null) {
          return const MainNavigator();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

// --- TU CÓDIGO DE NAVEGACIÓN SE QUEDA EXACTAMENTE IGUAL ---
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0; 
  final ScrollController _feedScrollController = ScrollController(); 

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
              _feedScrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
              );
            } else {
              setState(() {
                _currentIndex = 0;
              });
            }
          },
          child: const Text(
            'Thredz',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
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
          setState(() {
            _currentIndex = newIndex;
          });
        },
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.checkroom_outlined), selectedIcon: Icon(Icons.checkroom), label: 'Armario'),
          NavigationDestination(icon: Icon(Icons.forum_outlined), selectedIcon: Icon(Icons.forum), label: 'Comunidades'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}