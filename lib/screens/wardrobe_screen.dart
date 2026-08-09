import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart'; // El nuevo paquete para abrir Google
import '../widgets/clothing_card.dart';
import '../services/ai_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  bool _isAnalyzing = false;

  Future<void> _pickImageAndAnalyze() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _isAnalyzing = true;
      });

      final imageBytes = await image.readAsBytes();
      String result = await AiService.analyzeClothing(imageBytes);

      setState(() {
        _isAnalyzing = false;
      });
      
      // Limpiamos los saltos de línea y cortamos por el símbolo |
      result = result.replaceAll('\n', '').trim();
      List<String> aiData = result.split('|');
      
      // Por seguridad, aseguramos que siempre haya 5 huecos aunque la IA falle
      while(aiData.length < 5) {
        aiData.add('');
      }

      if (mounted) {
        _showSmartForm(context, aiData);
      }
    }
  }

  void _showSmartForm(BuildContext context, List<String> aiData) {
    // Pre-rellenamos los controladores
    final categoryCtrl = TextEditingController(text: aiData[0].trim());
    final colorCtrl = TextEditingController(text: aiData[1].trim());
    final styleCtrl = TextEditingController(text: aiData[2].trim());
    
    final brandText = aiData[3].trim().toLowerCase() == 'desconocida' ? '' : aiData[3].trim();
    final linkText = aiData[4].trim().toLowerCase() == 'sin link' ? '' : aiData[4].trim();
    
    final brandCtrl = TextEditingController(text: brandText);
    final linkCtrl = TextEditingController(text: linkText);

    // Función para buscar en Google
    Future<void> openGoogleSearch() async {
      String query = '${brandCtrl.text} ${categoryCtrl.text} ${colorCtrl.text} ${styleCtrl.text}';
      query = query.trim().replaceAll(' ', '+');
      final Uri url = Uri.parse('https://www.google.com/search?q=$query');

      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir el navegador')),
          );
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Para que suba con el teclado
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.amber),
                  SizedBox(width: 8),
                  Text('Prenda Detectada', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              
              _buildTextField('Categoría', categoryCtrl),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildTextField('Color', colorCtrl)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('Estilo', styleCtrl)),
                ],
              ),
              const SizedBox(height: 12),
              _buildTextField('Marca', brandCtrl, hint: 'Ej. Nike, Zara...'),
              const SizedBox(height: 12),
              
              // El botón buscador
              OutlinedButton.icon(
                onPressed: openGoogleSearch,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[700],
                  side: BorderSide(color: Colors.blue[200]!),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.search),
                label: const Text('Buscar link exacto en Google'),
              ),
              const SizedBox(height: 12),
              
              _buildTextField('Link del artículo (Opcional)', linkCtrl, hint: 'Pega el enlace aquí...', icon: Icons.link),
              
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async { // <-- Ojo, ahora es async
                    String link = linkCtrl.text.trim().toLowerCase();
                    String brand = brandCtrl.text.trim().toLowerCase();
                    String category = categoryCtrl.text.trim();
                    String color = colorCtrl.text.trim();
                    String style = styleCtrl.text.trim();

                    // --- 1. ESCUDO ANTI-SPAM ---
                    if (link.isNotEmpty && brand.isNotEmpty && brand != 'desconocida') {
                      if (!link.startsWith('http')) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('⚠️ El link debe empezar por http:// o https://'), backgroundColor: Colors.redAccent),
                        );
                        return; 
                      }
                      String normalizedBrand = brand.replaceAll(' ', '').replaceAll('&', 'and');
                      String firstWord = brand.split(' ')[0];

                      if (!link.contains(normalizedBrand) && !link.contains(firstWord)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('🛑 Link sospechoso: No parece coincidir con la marca.'), backgroundColor: Colors.redAccent),
                        );
                        return; 
                      }
                    }

                    // --- 2. GUARDAR EN SUPABASE ---
                    try {
                      final supabase = Supabase.instance.client;
                      final user = supabase.auth.currentUser;

                      // Comprobamos que el usuario realmente haya iniciado sesión
                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('⚠️ Inicia sesión para guardar ropa'), backgroundColor: Colors.orange),
                        );
                        return;
                      }

                      // Mostramos mensaje de "Guardando..."
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('⏳ Guardando prenda en la nube...')),
                      );

                      // Insertamos la fila en la tabla de Excel (clothes)
                      await supabase.from('clothes').insert({
                        'user_id': user.id, // ¡El DNI del usuario!
                        'category': category,
                        'color': color,
                        'style': style,
                        'brand': brand,
                        'link': linkCtrl.text.trim(), // Guardamos el link original sin minúsculas
                      });

                      if (context.mounted) {
                        Navigator.pop(context); // Cierra el formulario
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('✅ ¡Prenda guardada con éxito!'), backgroundColor: Colors.green),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('❌ Error al guardar: $e'), backgroundColor: Colors.redAccent),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Guardar en mi armario', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // Mini-función para los TextField
  Widget _buildTextField(String label, TextEditingController controller, {String? hint, IconData? icon}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Añadir al armario', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.photo_library, color: Colors.white)),
                title: const Text('Foto o Galería (Auto-IA)'),
                subtitle: const Text('La IA detectará el color y estilo por ti'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageAndAnalyze();
                },
              ),
              ListTile(
                leading: CircleAvatar(backgroundColor: Colors.grey[200], child: const Icon(Icons.receipt_long, color: Colors.black)),
                title: const Text('Escanear Ticket'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: 6,
            itemBuilder: (context, index) {
              return const ClothingCard(category: 'Pantalón Cargo', brand: 'Pull & Bear');
            },
          ),
          if (_isAnalyzing)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text('Analizando prenda... ✨', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOptions(context),
        backgroundColor: Colors.black,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Añadir', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}