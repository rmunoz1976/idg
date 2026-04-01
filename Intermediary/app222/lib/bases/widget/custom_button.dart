// Importaciones de paquetes necesarios
import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado de botón que incluye múltiples funcionalidades:
/// - Texto simple o multilínea
/// - Indicador de carga
/// - Personalización de colores y dimensiones
class CustomButton extends StatelessWidget {
  // Propiedades del widget
  final String text;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;
  final bool isFullWidth;
  final Color backgroundColor;
  final Color textColor;
  final bool multiLine;
  final bool isLoading;

  /// Constructor del botón personalizado
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.padding = const EdgeInsets.all(0),
    this.isFullWidth = false,
    this.backgroundColor = AppConst.primaryLightGreen,
    this.textColor = Colors.white,
    this.multiLine = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        // Ajusta el ancho si isFullWidth es true
        width: isFullWidth ? double.infinity : null,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 2,
            // Efecto de deshabilitado con opacidad reducida
            disabledBackgroundColor: backgroundColor.withAlpha((backgroundColor.a * 0.7).round()),
          ),
          // Deshabilita el botón si está en estado de carga
          onPressed: isLoading ? null : onPressed,
          child: isLoading ? _buildLoadingIndicator() : (multiLine ? _buildMultiLineText() : _buildSingleLineText()),
        ),
      ),
    );
  }

  /// Construye el indicador de carga circular
  Widget _buildLoadingIndicator() {
    return SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation<Color>(textColor)));
  }

  /// Construye el texto en una sola línea
  Widget _buildSingleLineText() {
    return Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textColor));
  }

  /// Construye el texto en múltiples líneas (separadas por \n)
  Widget _buildMultiLineText() {
    final parts = text.split('\n');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Primera línea (normalmente más destacada)
        Text(parts[0], style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textColor)),
        // Segunda línea (si existe)
        if (parts.length > 1) Text(parts[1], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: textColor)),
      ],
    );
  }
}
