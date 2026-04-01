import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Función que muestra un cuadro de diálogo de confirmación para eliminar.
/// Utiliza el paquete Get para gestionar la navegación del diálogo.

Future<bool?> showDeleteConfirmationDialog({required String pageName}) {
  // Se utiliza el método Get.dialog para mostrar el cuadro de diálogo de confirmación.
  return Get.dialog<bool>(
    AlertDialog(
      // Título del cuadro de diálogo donde se indica qué página se va a eliminar.
      title: Text('Confirm Delete $pageName'),
      // Mensaje de confirmación sobre la acción de eliminar.
      content: Text('Are you sure you want to delete this $pageName?'),
      actions: [
        // Botón de cancelación que cierra el diálogo con el resultado "false".
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
        // Botón de confirmación que cierra el diálogo con el resultado "true".
        TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
      ],
    ),
  );
}
