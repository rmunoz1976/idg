import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado que representa un campo de búsqueda con estilos específicos
/// y funcionalidad de limpieza del texto.
class SearchField extends StatelessWidget {
  // Controlador para manejar el texto del campo de búsqueda
  final TextEditingController controller;

  // Texto que se muestra como etiqueta cuando el campo está vacío
  final String labelText;

  // Callback que se ejecuta cuando se presiona el botón de filtro/limpieza
  final VoidCallback onFilter;

  /// Constructor del widget
  const SearchField({super.key, required this.controller, required this.labelText, required this.onFilter});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Decoración del contenedor principal con sombra
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: AppConst.primaryLightGreen.withAlpha(51), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      // Campo de texto personalizado
      child: TextField(
        controller: controller,
        // Estilo del texto ingresado
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          // Color de fondo con transparencia
          fillColor: AppConst.primaryDarkGreen.withAlpha(51),
          labelText: labelText,
          // Estilo de la etiqueta
          labelStyle: const TextStyle(color: AppConst.textLight, fontSize: 14),
          hintStyle: TextStyle(color: AppConst.textLight.withAlpha(153)),
          // Icono de búsqueda como prefijo
          prefixIcon: Container(padding: const EdgeInsets.all(12), child: const Icon(Icons.search, color: AppConst.primaryLightGreen, size: 24)),
          // Estilos del borde en diferentes estados
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppConst.primaryLightGreen, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppConst.primaryLightGreen, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppConst.primaryLightGreen, width: 3),
          ),
          // Icono de limpieza que aparece solo cuando hay texto
          suffixIcon:
              controller.text.isNotEmpty
                  ? IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppConst.primaryLightGreen.withAlpha(51), shape: BoxShape.circle),
                      child: const Icon(Icons.clear, color: AppConst.primaryLightGreen, size: 20),
                    ),
                    onPressed: () {
                      controller.clear();
                      onFilter();
                    },
                  )
                  : null,
          // Espaciado interno del contenido
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        ),
      ),
    );
  }
}
