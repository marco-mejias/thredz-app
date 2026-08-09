import 'package:flutter/material.dart';
import '../widgets/post_item.dart';

class FeedScreen extends StatelessWidget {
  // Pedimos el "mando a distancia" desde fuera
  final ScrollController scrollController;

  const FeedScreen({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      
      body: ListView.builder(
        controller: scrollController, // Conectamos el mando a nuestra lista
        padding: const EdgeInsets.all(16),
        itemCount: 5, // Pongo 5 para que puedas hacer scroll y probarlo
        itemBuilder: (context, index) {
          return const PostItem(
            username: 'ModaNinja',
            timeAgo: 'Hace 2 horas',
            content: 'Tengo una cena informal mañana, va a hacer bastante frío. ¿Ideas?',
          );
        },
      ),
      // Hemos eliminado el floatingActionButton (el lápiz)
    );
  }
}