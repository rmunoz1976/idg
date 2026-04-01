import 'package:flutter/material.dart';

/// Widget contenedor para formularios con estilo predefinido.
///
/// Proporciona un fondo semitransparente con bordes redondeados y padding interno.
/// Permite controlar la alineación de sus hijos (centrados o no).
class FormContainer extends StatelessWidget {
  /// Lista de widgets hijos que se mostrarán dentro del contenedor
  final List<Widget> children;

  /// Determina si los hijos deben centrarse verticalmente
  final bool centered;

  /// Constructor del contenedor de formulario
  const FormContainer({super.key, required this.children, this.centered = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, 0.5), borderRadius: BorderRadius.circular(15.0)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: children,
      ),
    );
  }
}
