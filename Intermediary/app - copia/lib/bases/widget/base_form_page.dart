import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget que representa una página base para formularios con opciones de personalización.
/// Proporciona una estructura consistente para todas las páginas de formulario de la aplicación.
class BaseFormPage extends StatelessWidget {
  // Título que se muestra en la AppBar
  final String title;

  // Widget del formulario que se mostrará en el cuerpo de la página
  final Widget form;

  // Indica si la página debe mostrar un fondo decorativo
  final bool hasBackground;

  // Controla si el formulario debe centrarse en la pantalla
  final bool centerForm;

  /// Constructor que inicializa la página base de formulario
  const BaseFormPage({super.key, required this.title, required this.form, this.hasBackground = true, this.centerForm = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0, // Elimina la sombra de la AppBar
      ),
      body: Stack(
        children: [
          // Muestra el fondo condicionalmente
          if (hasBackground) _buildBackground(),

          // Renderiza el formulario centrado o normal según la configuración
          centerForm
              ? Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20.0), child: form))
              : SingleChildScrollView(padding: const EdgeInsets.all(20.0), child: form),
        ],
      ),
    );
  }

  /// Construye el widget de fondo usando una imagen decorativa
  Widget _buildBackground() {
    return Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(AppConst.backgroundImagePath), fit: BoxFit.cover)));
  }
}
