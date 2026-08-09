import 'package:flutter/material.dart';

class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos un Scaffold interno para poder tener nuestro propio botón flotante
    return Scaffold(
      backgroundColor: Colors.white,
      
      // El botón flotante para crear una nueva comunidad
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => print("Abrir formulario: Crear Comunidad"),
        backgroundColor: Colors.black,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Crear',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      
      // ListView nos permite hacer scroll en toda la pantalla
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- 1. BARRA DE BÚSQUEDA ---
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Buscar ropa, estilos, foros...',
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- 2. MIS COMUNIDADES (Scroll Horizontal) ---
          const Text(
            'Tus Comunidades',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100, // Altura fija para la lista horizontal
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 4, // 4 comunidades de prueba
              itemBuilder: (context, index) {
                List<String> misForos = ['StreetwearES', 'Y2K_Vibes', 'Sneakers', 'Ofertas'];
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.black87,
                        child: Text(
                          'c/', // Estilo Reddit (c/ de Comunidad)
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        misForos[index],
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // --- 3. DESCUBRIR (Lista Vertical de sugerencias) ---
          const Text(
            'Descubrir',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          
          // Usamos shrinkWrap para que este ListView funcione dentro del ListView principal
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // Desactiva su propio scroll
            itemCount: 5,
            itemBuilder: (context, index) {
              return const _CommunityTile(
                name: 'Moda Low Cost',
                members: '12.4k miembros',
                description: 'Encuentra clones y chollos de Bershka, Pull&Bear y Zara.',
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- NUESTRO MINI-LEGO: La tarjeta de la comunidad ---
// Lo ponemos en este mismo archivo porque de momento solo se usa aquí
class _CommunityTile extends StatelessWidget {
  final String name;
  final String members;
  final String description;

  const _CommunityTile({
    required this.name,
    required this.members,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icono
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey[200],
            child: const Icon(Icons.forum, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          
          // Textos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'c/$name',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  members,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          // Botón de Unirse
          TextButton(
            onPressed: () => print("Unido a la comunidad"),
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey[100],
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Unirse', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}