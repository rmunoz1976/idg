import 'package:app/bases/widget/app_styles.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';

class CustomDropdown extends StatelessWidget {
  final String label;
  final List<String> items;
  final String? value;
  final String? errorText;
  final Function(String?) onChanged;
  final IconData? prefixIcon;
  final double? iconSize;
  final bool enabled;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.errorText,
    required this.onChanged,
    this.prefixIcon,
    this.iconSize = 24.0,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final menuWidth = screenWidth * 1;
    final double itemHeight = 48.0;
    final double menuMaxHeight = itemHeight * 5.5;

    final List<DropdownMenuItem<String>> dropdownItems =
        items
            .map<DropdownMenuItem<String>>(
              (String value) => DropdownMenuItem<String>(
                value: value,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.red, width: 1.0))),
                  child: Text(value, overflow: TextOverflow.ellipsis),
                ),
              ),
            )
            .toList();

    return SizedBox(
      width: menuWidth,
      child: Theme(
        data: Theme.of(context).copyWith(
          popupMenuTheme: PopupMenuThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
            elevation: 4,
            color: Colors.grey[800],
          ),
        ),
        child: DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: AppConst.textLight),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: enabled ? AppConst.primaryLightGreen : Colors.grey, size: iconSize) : null,
            errorText: errorText,
            errorStyle: const TextStyle(color: AppConst.validationErrorTextColor),
            enabledBorder: AppStyles.inputBorder,
            focusedBorder: AppStyles.focusedInputBorder,
            errorBorder: AppStyles.errorInputBorder,
            focusedErrorBorder: AppStyles.focusedErrorInputBorder,
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            filled: true,
            fillColor: Colors.transparent, // Importante: hace que el fondo sea transparente
          ),
          style: TextStyle(color: enabled ? Colors.white : Colors.grey),
          items: dropdownItems,
          iconEnabledColor: enabled ? AppConst.primaryLightGreen : Colors.grey,
          onChanged: enabled ? onChanged : null,
          isExpanded: true,
          dropdownColor: Colors.grey[900],
          alignment: Alignment.centerLeft,
          menuMaxHeight: menuMaxHeight,
          selectedItemBuilder: (BuildContext context) {
            return items.map<Widget>((String item) {
              return Text(item, style: TextStyle(color: enabled ? Colors.white : Colors.grey), overflow: TextOverflow.ellipsis);
            }).toList();
          },
        ),
      ),
    );
  }
}

/*
import 'package:app/bases/widget/app_styles.dart';
import 'package:app/core/app_constants.dart';
import 'package:flutter/material.dart';

/// Widget personalizado de dropdown que implementa un menú desplegable con estilos consistentes
/// y validación de errores. Soporta iconos prefijos y personalización de tamaño.
class CustomDropdown extends StatelessWidget {
  // Propiedades públicas del widget
  final String label;
  final List<String> items;
  final String? value;
  final String? errorText;
  final Function(String?) onChanged;
  final IconData? prefixIcon;
  final double? iconSize;
  final bool enabled; // Nuevo parámetro
  final BoxDecoration? decoration; // Nuevo parámetro

  /// Constructor del widget con parámetros requeridos y opcionales
  const CustomDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.errorText,
    required this.onChanged,
    this.prefixIcon,
    this.iconSize = 24.0,
    this.enabled = true, // Valor por defecto
    this.decoration, // Opcional
  });

  @override
  Widget build(BuildContext context) {
    // Obtener el ancho de la pantalla para ajustar el menú
    final screenWidth = MediaQuery.of(context).size.width;
    final menuWidth = screenWidth * 1;

    // Configuración de altura máxima del menú para mostrar aproximadamente 5 items
    final double itemHeight = 48.0;
    final double menuMaxHeight = itemHeight * 5.5;

    // Construcción de los items del dropdown con borde inferior rojo
    final List<DropdownMenuItem<String>> dropdownItems =
        items
            .map<DropdownMenuItem<String>>(
              (String value) => DropdownMenuItem<String>(
                value: value,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.red, width: 1.0))),
                  child: Text(value, overflow: TextOverflow.ellipsis),
                ),
              ),
            )
            .toList();

    // Estilo base del input
    InputDecoration baseDecoration = InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppConst.textLight),
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppConst.primaryLightGreen, size: iconSize) : null,
      errorText: errorText,
      errorStyle: const TextStyle(color: AppConst.validationErrorTextColor),
      enabledBorder: AppStyles.inputBorder,
      focusedBorder: AppStyles.focusedInputBorder,
      errorBorder: AppStyles.errorInputBorder,
      focusedErrorBorder: AppStyles.focusedErrorInputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    );

    // Combinar con decoration si se proporciona
    if (decoration != null) {
      baseDecoration = baseDecoration.copyWith(
        border:
            decoration?.border != null
                ? OutlineInputBorder(borderSide: decoration!.border as BorderSide, borderRadius: BorderRadius.circular(10.0))
                : null,
        filled: true,
        fillColor: decoration?.color,
      );

      if (decoration?.boxShadow != null && decoration!.boxShadow!.isNotEmpty) {
        baseDecoration = baseDecoration.copyWith(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: decoration!.boxShadow!.first.color, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: decoration!.boxShadow!.first.color, width: 2.0),
          ),
        );
      }
    }

    // Estilo cuando está deshabilitado
    if (!enabled) {
      baseDecoration = baseDecoration.copyWith(
        fillColor: Colors.grey,,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIconColor: Colors.grey,
      );
    }

    return SizedBox(
      width: menuWidth,
      child: Theme(
        data: Theme.of(context).copyWith(
          popupMenuTheme: PopupMenuThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
            elevation: 4,
            color: Colors.grey[800],
          ),
        ),
        child: DropdownButtonFormField<String>(
          value: value,
          decoration: baseDecoration,
          style: TextStyle(color: enabled ? Colors.white : Colors.grey),
          items: dropdownItems,
          iconEnabledColor: enabled ? AppConst.primaryLightGreen : Colors.grey,
          onChanged: enabled ? onChanged : null,
          isExpanded: true,
          dropdownColor: Colors.grey[900],
          alignment: Alignment.centerLeft,
          menuMaxHeight: menuMaxHeight,
          selectedItemBuilder: (BuildContext context) {
            return items.map<Widget>((String item) {
              return Text(item, style: TextStyle(color: enabled ? Colors.white : Colors.grey), overflow: TextOverflow.ellipsis);
            }).toList();
          },
        ),
      ),
    );
  }
}
*/
