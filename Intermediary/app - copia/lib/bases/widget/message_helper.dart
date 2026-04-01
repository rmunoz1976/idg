import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Clase helper para mostrar mensajes tipo snackbar en la aplicación
/// Utiliza GetX para la gestión de los mensajes
class MessageHelper {
  /// Muestra un mensaje de éxito con estilo verde
  static void showSuccess(String title, String message) {
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);
  }

  /// Muestra un mensaje de error con estilo rojo
  /// Tiene una duración más larga y estilo flotante para mayor visibilidad
  static void showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 10),
      isDismissible: true,
      snackStyle: SnackStyle.FLOATING,
      margin: const EdgeInsets.all(10),
    );
  }
}
