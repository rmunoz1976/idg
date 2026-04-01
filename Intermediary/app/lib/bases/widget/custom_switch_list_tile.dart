import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado que crea un SwitchListTile con estilos y colores personalizables
/// Permite mostrar un interruptor con icono, título y colores diferentes para estados activo/inactivo
class CustomSwitchListTile extends StatelessWidget {
  // Propiedades requeridas
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  // Propiedades opcionales con valores por defecto
  final IconData icon;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTrackColor;
  final Color inactiveTrackColor;
  final Color activeIconColor;
  final Color inactiveIconColor;

  /// Colores por defecto para el track (fondo) del Switch
  /// Usa valores hexadecimales con alpha incluido (50% = 0x80)
  static const Color _defaultActiveTrackColor = Color(0x8027AE60); // primaryLightGreen con 50% alpha
  static const Color _defaultInactiveTrackColor = Color(0x80E0E0E0); // grey.shade300 con 50% alpha

  /// Constructor del widget
  const CustomSwitchListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon = Icons.lightbulb,
    this.activeColor = AppConst.primaryLightGreen,
    this.inactiveColor = const Color(0xFFBDBDBD), // grey.shade400
    this.activeTrackColor = _defaultActiveTrackColor,
    this.inactiveTrackColor = _defaultInactiveTrackColor,
    this.activeIconColor = Colors.white,
    this.inactiveIconColor = const Color(0xFF616161), // grey.shade700
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(
        title,
        // Cambia el color del texto según el estado del switch
        style: TextStyle(color: value ? activeColor : inactiveColor, fontWeight: FontWeight.bold),
      ),
      value: value,
      onChanged: onChanged,
      // Configuración de colores para el estado activo
      activeColor: activeColor,
      activeTrackColor: activeTrackColor,
      // Configuración de colores para el estado inactivo
      inactiveThumbColor: inactiveColor,
      inactiveTrackColor: inactiveTrackColor,
      // Icono que cambia de color según el estado
      secondary: Icon(icon, color: value ? activeIconColor : inactiveIconColor),
      // Padding horizontal constante
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
    );
  }
}
