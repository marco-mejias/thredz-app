import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController maneja la lógica de las 3 pestañas automáticamente
    return DefaultTabController(
      length: 3, // Número de pestañas
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: const Text('@usuario_creador', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          actions: [
            // Botón de las Monedas
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                  SizedBox(width: 4),
                  Text('450', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
          ],
        ),
        body: Column(
          children: [
            // --- 1. CABECERA DEL PERFIL ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // El Avatar con un "Marco Premium" comprado con monedas
                  Container(
                    padding: const EdgeInsets.all(3), // Grosor del marco
                    decoration: const BoxDecoration(
                      color: Colors.purpleAccent, // Color del marco cosmético
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.person, color: Colors.white, size: 40),
                    ),
                  ),
                  const SizedBox(width: 20),
                  
                  // Estadísticas (Posts, Seguidores, Siguiendo)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat('Posts', '12'),
                        _buildStat('Seguidores', '840'),
                        _buildStat('Siguiendo', '155'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Biografía y botones de acción
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amante del Streetwear 🛹\nOutfit check todos los viernes.', style: TextStyle(fontSize: 14)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Editar Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Mi Tienda (Wants)', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- 2. BARRA DE PESTAÑAS (TABS) ---
            const TabBar(
              indicatorColor: Colors.black,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(icon: Icon(Icons.grid_on), text: 'Posts'),
                Tab(icon: Icon(Icons.bookmark_border), text: 'Guardados'),
                Tab(icon: Icon(Icons.shopping_bag_outlined), text: 'Wants'),
              ],
            ),

            // --- 3. CONTENIDO DE LAS PESTAÑAS ---
            Expanded(
              child: TabBarView(
                children: [
                  // Pestaña 1: Cuadrícula de fotos de Posts
                  GridView.builder(
                    itemCount: 12,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemBuilder: (context, index) => Container(color: Colors.grey[300]),
                  ),
                  
                  // Pestaña 2: Guardados
                  const Center(child: Text('No tienes outfits guardados aún')),
                  
                  // Pestaña 3: Wants (Carrito de deseos público)
                  const Center(child: Text('Tu lista de prendas deseadas')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mini función auxiliar para crear los textos de estadísticas y no repetir código
  Widget _buildStat(String label, String count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}