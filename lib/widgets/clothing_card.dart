import 'package:flutter/material.dart';

class ClothingCard extends StatelessWidget {
  // Estos son los "parámetros" que le pasaremos a nuestro Lego
  final String category;
  final String brand;
  final Color cardColor;

  const ClothingCard({
    super.key,
    required this.category,
    required this.brand,
    this.cardColor = const Color(0xFFF5F5F5), // Un gris muy clarito por defecto
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        // Le añadimos una sombra sutil para que parezca profesional
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Aquí irá la foto en el futuro, por ahora un icono
          const Icon(Icons.checkroom, size: 40, color: Colors.black54),
          const SizedBox(height: 12),
          
          // La categoría (ej: "Pantalón Cargo")
          Text(
            category,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          
          // La marca (ej: "Pull & Bear")
          Text(
            brand,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}