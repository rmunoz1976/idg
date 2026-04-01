import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado de campo de texto que incluye múltiples opciones de configuración
/// como iconos, validación, toggle de visibilidad para contraseñas y estilos personalizados.
class CustomTextField extends StatelessWidget {
  // Controlador para manejar el texto ingresado
  final TextEditingController controller;

  // Texto de la etiqueta del campo
  final String label;

  // Texto de sugerencia dentro del campo
  final String? hintText;

  // Icono principal (en desuso, preferir prefixIcon)
  final IconData? icon;

  // Icono que aparece al inicio del campo
  final IconData? prefixIcon;

  // Icono que aparece al final del campo
  final IconData? suffixIcon;

  // Mensaje de error a mostrar
  final String? errorText;

  // Función llamada cuando cambia el texto
  final Function(String)? onChanged;

  // Función llamada al hacer tap en el campo
  final VoidCallback? onTap;

  // Tipo de teclado a mostrar
  final TextInputType keyboardType;

  // Si el texto debe ocultarse (para contraseñas)
  final bool obscureText;

  // Muestra un botón para alternar visibilidad del texto
  final bool showVisibilityToggle;

  // Longitud máxima del texto
  final int? maxLength;

  // Notificador para controlar visibilidad de contraseña
  final ValueNotifier<bool>? isPasswordVisible;

  // Si el campo es de solo lectura
  final bool readOnly;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.icon,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
    this.onTap,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.showVisibilityToggle = false,
    this.maxLength,
    this.isPasswordVisible,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      // Oculta el texto si obscureText es true y no se está mostrando la contraseña
      obscureText: obscureText && !(isPasswordVisible?.value ?? false),
      style: const TextStyle(color: Colors.white),
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppConst.textLight),
        hintText: hintText,
        hintStyle: const TextStyle(color: AppConst.primaryLightGreen),
        // Prioriza prefixIcon sobre icon (que está en desuso)
        prefixIcon:
            icon != null
                ? Icon(icon, color: AppConst.primaryLightGreen)
                : prefixIcon != null
                ? Icon(prefixIcon, color: AppConst.primaryLightGreen)
                : null,
        suffixIcon: _buildSuffixIcon(),
        errorText: errorText,

        errorStyle: const TextStyle(color: AppConst.validationErrorTextColor),

        enabledBorder: inputBorder,
        focusedBorder: focusedInputBorder,
        errorBorder: errorInputBorder,
        focusedErrorBorder: focusedErrorInputBorder,
        counterText: '',
        // Padding interno para mejor espaciado
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
      keyboardType: keyboardType,
      onChanged: onChanged,
      maxLength: maxLength,
    );
  }

  /// Construye el icono sufijo según la configuración:
  /// - Si showVisibilityToggle es true, muestra un botón para alternar visibilidad
  /// - Si suffixIcon está definido, muestra ese icono
  /// - En otros casos, no muestra nada
  Widget? _buildSuffixIcon() {
    if (showVisibilityToggle) {
      return IconButton(
        icon: Icon((isPasswordVisible?.value ?? false) ? Icons.visibility_off : Icons.visibility, color: AppConst.primaryLightGreen),
        onPressed: () => isPasswordVisible?.value = !(isPasswordVisible?.value ?? false),
      );
    } else if (suffixIcon != null) {
      return Icon(suffixIcon, color: AppConst.primaryLightGreen);
    }
    return null;
  }

  // Estilo del borde en estado normal
  static final inputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: AppConst.primaryLightGreen, width: 1),
    borderRadius: BorderRadius.circular(10.0),
  );

  // Estilo del borde cuando el campo está enfocado
  static final focusedInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: AppConst.primaryLightGreen, width: 3),
    borderRadius: BorderRadius.circular(10.0),
  );

  // Estilo del borde cuando hay error
  static final errorInputBorder = OutlineInputBorder(
    borderSide: const BorderSide(color: AppConst.validationErrorInputBorderColor, width: 1),
    borderRadius: BorderRadius.circular(10.0),
  );

  // Estilo del borde cuando hay error y está enfocado
  static final focusedErrorInputBorder = OutlineInputBorder(
    borderSide: const BorderSide(color: AppConst.validationErrorInputBorderColor, width: 3),
    borderRadius: BorderRadius.circular(10.0),
  );
}
