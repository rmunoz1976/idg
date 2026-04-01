import 'package:flutter/material.dart';

// Widget que muestra botones de acción para formularios (limpiar y guardar/actualizar)
// Maneja estados de carga, validación y modo edición
class ActionButtons extends StatelessWidget {
  // Variables finales con tipos explícitos
  final bool isSaving;
  final bool isFormValid;
  final bool isEditing;
  final VoidCallback onClearPressed;
  final VoidCallback onSavePressed;
  final String clearText;
  final String saveText;
  final String updateText;

  // Constructor con parámetros requeridos y opcionales
  const ActionButtons({
    super.key,
    required this.isSaving,
    required this.isFormValid,
    required this.isEditing,
    required this.onClearPressed,
    required this.onSavePressed,
    this.clearText = 'Clear',
    this.saveText = 'Save',
    this.updateText = 'Update',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Botón para limpiar el formulario
        Expanded(
          child: ElevatedButton(
            onPressed: isSaving ? null : onClearPressed,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300]),
            child: Text(clearText, style: const TextStyle(color: Colors.black)),
          ),
        ),

        // Espaciado entre botones
        const SizedBox(width: 10),

        // Botón principal (Guardar/Actualizar)
        Expanded(
          flex: 2, // Ocupa el doble de espacio que el botón de limpiar
          child: ElevatedButton(
            // Deshabilita el botón si está guardando o el formulario no es válido
            onPressed: isSaving || !isFormValid ? null : onSavePressed,
            child: isSaving ? const CircularProgressIndicator(color: Colors.white) : Text(isEditing ? updateText : saveText),
          ),
        ),
      ],
    );
  }
}
