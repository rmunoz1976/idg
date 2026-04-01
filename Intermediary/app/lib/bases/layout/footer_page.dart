import 'package:flutter/material.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';

/// Widget base que proporciona una estructura común para las pantallas de la app.
/// Incluye un footer personalizado con el nombre de usuario y un texto configurable.
class BaseLayout extends StatelessWidget {
  // Widget hijo que se mostrará en el cuerpo del layout
  final Widget child;

  const BaseLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Contenido principal de la pantalla
          child,

          // Footer fijo en la parte inferior
          _buildFooter(),
        ],
      ),
    );
  }

  /// Construye el footer que se muestra en la parte inferior de la pantalla
  Widget _buildFooter() {
    return Positioned(
      bottom: 1,
      left: 10,
      right: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nombre del usuario obtenido del StorageService
          Text(StorageService().getUserName(), style: _footerTextStyle()),

          // Texto configurable desde las constantes de la app
          Text(AppConst.subtitleText, style: _footerTextStyle(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  /// Estilo base para los textos del footer
  TextStyle _footerTextStyle({FontWeight fontWeight = FontWeight.normal, FontStyle fontStyle = FontStyle.normal}) {
    return TextStyle(
      color: const Color(0xFF424242),
      fontSize: 16,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      shadows: const [Shadow(blurRadius: 2, color: Colors.white30, offset: Offset(1, 1))],
    );
  }
}
