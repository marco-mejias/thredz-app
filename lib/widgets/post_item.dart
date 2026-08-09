import 'package:flutter/material.dart';

class PostItem extends StatelessWidget {
  final String username;
  final String content;
  final String timeAgo;

  const PostItem({
    super.key,
    required this.username,
    required this.content,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Quitamos el Card para que sea plano como Instagram
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- 1. CABECERA (Foto de perfil, nombre) ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black,
                  child: Icon(Icons.person, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    username,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const Icon(Icons.more_horiz, color: Colors.grey),
              ],
            ),
          ),

          // --- 2. LA FOTO DEL OUTFIT (El gran protagonista) ---
          AspectRatio(
            aspectRatio: 4 / 5, // Formato retrato típico de Instagram
            child: Image.network(
              'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=800&q=80',
              fit: BoxFit.cover,
              // Un pequeño loading mientras carga la foto de internet
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator(color: Colors.black)),
                );
              },
            ),
          ),

          // --- 3. BARRA DE ACCIONES (Likes, Compartir y la IA sutil) ---
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () => print("Like"),
              ),
              IconButton(
                icon: const Icon(Icons.send_outlined),
                onPressed: () => print("Compartir"),
              ),
              const Spacer(), // Empuja el siguiente botón a la derecha del todo
              
              // Botón sutil de Recrear con IA
              TextButton.icon(
                onPressed: () => print("Llamando a la IA..."),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black87,
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text(
                  'Recrear',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          // --- 4. TEXTO Y TIEMPO ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      TextSpan(
                        text: '$username ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: content),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  timeAgo,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}