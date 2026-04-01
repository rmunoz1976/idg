// Importación de paquetes necesarios
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/screens/home/home_page.dart';
import 'package:app/presentation/screens/splash/splash_page.dart';
import 'package:app/presentation/options/login/login_page.dart';
import 'package:app/presentation/options/register/register_user_page.dart';
import 'package:app/presentation/options/register/register_contact_page.dart';
import 'package:app/utils/clean/clean_console.dart';
import 'package:flutter/material.dart';
import 'core/constans/app_routes.dart';
import 'package:get/get.dart';

/// Función principal que se ejecuta al iniciar la app.
/// Se encarga de limpiar la consola de depuración,
/// inicializar los servicios necesarios y ejecutar la app.
Future<void> main() async {
  // Limpia la consola de depuración
  clearDebugConsole();

  // Asegura que el framework de Flutter esté completamente inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización del servicio de almacenamiento
  final storageService = StorageService();
  await storageService.init(); // Espera a que se inicialice correctamente

  // Registra el servicio de almacenamiento con GetX para acceso global
  Get.put<StorageService>(StorageService(), permanent: true);

  // Inicia la aplicación
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // Título de la aplicación
      title: 'Intermediary',

      // Deshabilita el banner de depuración en modo de desarrollo
      debugShowCheckedModeBanner: false,

      // Tema principal de la aplicación con un color primario verde
      theme: ThemeData(primarySwatch: Colors.green),

      // Ruta inicial, que carga la página de splash
      initialRoute: AppRoutes.splash,

      // Definición de las rutas y pantallas asociadas
      getPages: [
        // Ruta para la pantalla de splash
        GetPage(name: AppRoutes.splash, page: () => const SplashPage()),

        // Ruta para la pantalla de login
        GetPage(name: AppRoutes.login, page: () => const LoginPage()),

        // Ruta para la pantalla de inicio
        GetPage(name: AppRoutes.home, page: () => const HomePage()),

        // Ruta para la pantalla de registro de usuario
        GetPage(
          name: AppRoutes.userRegister,
          page: () => const UserRegisterPage(call: 'main'),
        ),

        // Ruta para la pantalla de registro de contacto del usuario
        GetPage(
          name: AppRoutes.userRegisterContact,
          page: () => const UserRegisterContactPage(),
        ),
      ],
    );
  }
}
