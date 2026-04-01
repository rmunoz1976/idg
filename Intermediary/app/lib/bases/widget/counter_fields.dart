// Importaciones de Flutter
import 'package:flutter/material.dart';

/// Widget que muestra un contador de resultados con un estilo visual específico.
/// Muestra un ícono junto a un texto que indica la cantidad de resultados.
class ResultsCounter extends StatelessWidget {
  // Variables finales que definen las propiedades del widget
  final int count; // Cantidad de resultados a mostrar
  final String resultsText; // Texto que acompaña al contador (ej: "results")

  // Constructor con parámetros requeridos y opcionales
  const ResultsCounter({
    super.key,
    required this.count,
    this.resultsText = 'results', // Valor por defecto para resultsText
  });

  /// Método build que define la estructura visual del widget.
  /// Crea un contenedor con bordes redondeados que contiene un ícono y texto.
  @override
  Widget build(BuildContext context) {
    return Container(
      // Estilo y espaciado del contenedor principal
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50], // Fondo azul claro
        borderRadius: BorderRadius.circular(20), // Bordes redondeados
        border: Border.all(color: Colors.blue[100]!), // Borde azul
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // La fila ocupa solo el espacio necesario
        children: [
          // Ícono de lista
          const Icon(Icons.list_alt, size: 16, color: Colors.blue),
          const SizedBox(width: 4), // Espaciador entre ícono y texto
          // Texto que muestra el contador y la etiqueta
          Text(
            "$count $resultsText",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800], // Texto azul oscuro
            ),
          ),
        ],
      ),
    );
  }
}
