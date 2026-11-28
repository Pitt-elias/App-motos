// Importa el paquete principal de Flutter para construir la interfaz visual (Material Design)
import 'package:flutter/material.dart';
// Importa el núcleo de Firebase para inicializar la conexión antes de usar servicios como Firestore
import 'package:firebase_core/firebase_core.dart';
// Importa la pantalla principal del catálogo de servicios (con filtros, selección y Modo Admin)
import 'features/services/presentation/view/services_dashboard_page.dart';
// Importa las opciones de configuración generadas para cada plataforma (web, android, ios)
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Punto de entrada de la aplicación; es 'async' porque inicializar Firebase toma tiempo (Future)
void main() async {
  // Asegura que el motor de Flutter esté listo antes de ejecutar operaciones asíncronas iniciales
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicializa Firebase usando las credenciales correspondientes a la plataforma actual (Web en este caso)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    try {
      final total = await FirebaseFirestore.instance.collection('servicios').get();
      print('📦 Lectura OK. Documentos actuales en servicios: ${total.docs.length}');
    } catch (e) {
      print('⚠️ Error al leer servicios en inicio: $e');
    }

    // 'print' (a diferencia de 'debugPrint' en web-server) muestra el mensaje en la consola del navegador (F12)
    print('✅ Firebase proyecto activo: ${Firebase.app().options.projectId}');
  } catch (e) {
    // Si algo falla durante la inicialización de Firebase, lo imprime para poder diagnosticarlo
    print('❌ Error al inicializar Firebase: $e');
  }

  // Arranca el árbol de widgets principal de la aplicación
  runApp(const MyApp());
}

// Widget raíz sin estado: define la configuración general de la app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      // Oculta la cinta roja de "DEBUG" en la esquina superior derecha
      debugShowCheckedModeBanner: false,
      // Pantalla inicial de prueba del catálogo conectada a la capa data y Firestore
      home: ServicesDashboardPage(),
    );
  }
}