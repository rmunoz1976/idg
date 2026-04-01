import 'package:flutter/material.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/bases/widget/custom_button.dart';

/// Widget que muestra los botones de acción para un formulario.
/// Contiene un botón de retroceso y un botón primario cuya apariencia
/// cambia según la validez del formulario.
class FormActionButtons extends StatelessWidget {
  // Variables finales agrupadas por tipo y relevancia
  final String backText;
  final String primaryText;
  final VoidCallback onBackPressed;
  final VoidCallback onPrimaryPressed;
  final bool isFormValid;
  final Color? primaryColor;

  /// Constructor con parámetros nombrados y valores por defecto
  const FormActionButtons({
    super.key,
    this.backText = 'Back',
    required this.primaryText,
    required this.onBackPressed,
    required this.onPrimaryPressed,
    required this.isFormValid,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Botón de retroceso
        Expanded(
          child: CustomButton(
            text: backText,
            onPressed: onBackPressed,
            backgroundColor: Colors.grey,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            textColor: Colors.black,
          ),
        ),

        const SizedBox(width: 20),

        // Botón primario con estado condicional
        Expanded(
          child: CustomButton(
            text: primaryText,
            onPressed: isFormValid ? onPrimaryPressed : null,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            textColor: Colors.black,
            backgroundColor:
                isFormValid
                    ? primaryColor ?? AppConst.primaryLightGreen
                    : (primaryColor ?? AppConst.primaryLightGreen).withAlpha((0.5 * 255).toInt()),
          ),
        ),
      ],
    );
  }
}
