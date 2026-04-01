import 'package:flutter/material.dart';
import 'dart:io';

// Widget personalizado para seleccionar archivos con estilo y validación
class CustomButtonFileSelector extends StatelessWidget {
  // Propiedades del widget
  final String label;
  final String? errorText;
  final File? selectedFile;
  final String selectFileText;
  final String fileNameText;
  final String extensionText;
  final VoidCallback onPressed;
  final Color primaryColor;
  final Color textColor;
  final Color errorColor;

  // Constructor con parámetros requeridos y opcionales
  const CustomButtonFileSelector({
    super.key,
    required this.label,
    required this.onPressed,
    this.errorText,
    this.selectedFile,
    this.selectFileText = 'Select File',
    this.fileNameText = 'File Name',
    this.extensionText = 'Extension',
    this.primaryColor = Colors.green,
    this.textColor = Colors.black54,
    this.errorColor = Colors.red,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiqueta del selector
        Text(label, style: TextStyle(color: errorText != null ? errorColor : textColor)),
        const SizedBox(height: 8),

        // Botón para seleccionar archivo
        OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: BorderSide(color: errorText != null ? errorColor : primaryColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.attach_file, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                selectedFile != null
                    ? selectedFile!.path
                        .split('/')
                        .last // Muestra el nombre del archivo
                    : selectFileText, // Texto por defecto
                style: TextStyle(color: textColor),
              ),
            ],
          ),
        ),

        // Mensaje de error si existe
        if (errorText != null)
          Padding(padding: const EdgeInsets.only(top: 4, left: 12), child: Text(errorText!, style: TextStyle(color: errorColor, fontSize: 12))),

        // Información del archivo seleccionado (nombre y extensión)
        if (selectedFile != null) ...[
          const SizedBox(height: 8),
          Text('$fileNameText: ${selectedFile!.path.split('/').last.split('.').first}', style: TextStyle(color: textColor)),
          const SizedBox(height: 4),
          Text('$extensionText: ${selectedFile!.path.split('.').last}', style: TextStyle(color: textColor)),
        ],
      ],
    );
  }
}
