// Importaciones de paquetes Flutter y locales
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado que extiende DropdownButtonFormField para mantener consistencia
/// en la UI de la aplicación y reutilizar estilos comunes.
///
/// Es un componente genérico que puede trabajar con cualquier tipo de dato [T].
class CustomDropdownButtonFormField<T> extends StatelessWidget {
  // Propiedades del widget
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String label;
  final IconData? icon;
  final IconData? prefixIcon;
  final String? errorText;
  final bool isExpanded;
  final String? hint;

  /// Constructor del dropdown personalizado.
  ///
  /// [value]: Valor seleccionado actualmente
  /// [items]: Lista de elementos para mostrar en el dropdown
  /// [onChanged]: Callback cuando se selecciona un elemento
  /// [label]: Texto de la etiqueta del campo
  /// [icon]: Icono opcional para mostrar
  /// [prefixIcon]: Icono opcional como prefijo
  /// [errorText]: Mensaje de error a mostrar
  /// [isExpanded]: Si el dropdown debe expandirse para llenar el espacio
  /// [hint]: Texto de sugerencia cuando no hay selección
  const CustomDropdownButtonFormField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.label,
    this.icon,
    this.prefixIcon,
    this.errorText,
    this.isExpanded = false,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    // Implementación del DropdownButtonFormField con estilos personalizados
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      isExpanded: isExpanded,
      // Estilo del texto seleccionado
      style: const TextStyle(color: Colors.white),
      // Color de fondo del menú desplegable
      dropdownColor: Colors.grey[900],
      // Configuración de la decoración del input
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppConst.textLight),
        hintText: hint,
        hintStyle: const TextStyle(color: Color.fromARGB(255, 180, 165, 214)),
        // Lógica para mostrar icono o prefijoIcon según disponibilidad
        prefixIcon:
            icon != null
                ? Icon(icon, color: AppConst.primaryLightGreen)
                : prefixIcon != null
                ? Icon(prefixIcon, color: AppConst.primaryLightGreen)
                : null,
        errorText: errorText,
        errorStyle: const TextStyle(color: AppConst.validationErrorTextColor),
        // Bordes personalizados importados de CustomTextField
        enabledBorder: CustomTextField.inputBorder,
        focusedBorder: CustomTextField.focusedInputBorder,
        errorBorder: CustomTextField.errorInputBorder,
        focusedErrorBorder: CustomTextField.focusedErrorInputBorder,
        // Padding interno del contenido
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
    );
  }
}
