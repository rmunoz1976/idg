import 'package:app/bases/widget/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app/core/constans/app_constants.dart';

/// Widget personalizado para campos de texto que manejan valores numéricos
/// con formato de millares (separadores de miles) y dos decimales.
///
/// Hereda de StatelessWidget y utiliza un TextField estándar con personalizaciones.
class CustomTextFieldMilesDec extends StatelessWidget {
  // Controlador para manejar el texto ingresado
  final TextEditingController controller;

  // Texto de la etiqueta del campo
  final String label;

  // Texto de sugerencia (placeholder)
  final String? hintText;

  // Icono principal (puede ser reemplazado por prefixIcon)
  final IconData? icon;

  // Tamaño del icono principal
  final double? iconSize;

  // Icono que aparece al inicio del campo
  final IconData? prefixIcon;

  // Icono que aparece al final del campo
  final IconData? suffixIcon;

  // Mensaje de error a mostrar
  final String? errorText;

  // Callback que se ejecuta cuando cambia el texto
  final Function(String)? onChanged;

  // Callback que se ejecuta al hacer tap en el campo
  final VoidCallback? onTap;

  // Indica si el campo es de solo lectura
  final bool readOnly;

  // Nodo de enfoque para controlar el foco del campo
  final FocusNode? focusNode;

  /// Constructor del widget que inicializa todas las propiedades
  const CustomTextFieldMilesDec({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.icon,
    this.iconSize,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    // Usa el focusNode proporcionado o crea uno nuevo si no se proporciona
    final focusNode = this.focusNode ?? FocusNode();

    // Agrega un listener al focusNode para formatear el número cuando pierde el foco
    focusNode.addListener(() {
      if (!focusNode.hasFocus) {
        _formatNumber(controller);
      }
    });

    // Retorna un TextField con todas las personalizaciones
    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: const TextStyle(color: Colors.white),
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppConst.textLight),
        hintText: hintText,
        hintStyle: const TextStyle(color: AppConst.primaryLightGreen),
        prefixIcon:
            icon != null
                ? Icon(icon, size: iconSize, color: AppConst.primaryLightGreen)
                : prefixIcon != null
                ? Icon(prefixIcon, color: AppConst.primaryLightGreen)
                : null,
        suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: AppConst.primaryLightGreen) : null,
        errorText: errorText,
        errorStyle: const TextStyle(color: AppConst.validationErrorTextColor),
        enabledBorder: CustomTextField.inputBorder,
        focusedBorder: CustomTextField.focusedInputBorder,
        errorBorder: CustomTextField.errorInputBorder,
        focusedErrorBorder: CustomTextField.focusedErrorInputBorder,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
      // Configura el teclado para números con decimales
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      // Filtra la entrada para permitir solo números con hasta 2 decimales
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
      onChanged: (value) {
        if (onChanged != null) {
          onChanged!(value);
        }
      },
    );
  }

  /// Formatea el número en el controlador agregando separadores de miles
  /// y asegurando exactamente 2 decimales.
  void _formatNumber(TextEditingController controller) {
    final text = controller.text;
    if (text.isEmpty) return;

    // Intenta parsear el texto a double
    double? value = double.tryParse(text);
    if (value == null) return;

    // Divide el número en parte entera y decimal (2 dígitos)
    final parts = value.toStringAsFixed(2).split('.');
    var integerPart = parts[0];
    final decimalPart = parts[1];

    // Agrega separadores de miles a la parte entera
    final result = StringBuffer();
    final length = integerPart.length;
    for (var i = 0; i < length; i++) {
      final digit = integerPart[i];
      final positionFromEnd = length - i - 1;
      if (positionFromEnd > 0 && positionFromEnd % 3 == 0) {
        result.write('$digit,');
      } else {
        result.write(digit);
      }
    }

    // Actualiza el texto en el controlador con el formato aplicado
    final formattedText = '${result.toString()}.$decimalPart';
    controller.value = controller.value.copyWith(text: formattedText, selection: TextSelection.collapsed(offset: formattedText.length));
  }
}
