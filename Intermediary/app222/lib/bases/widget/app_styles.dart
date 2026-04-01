import 'package:flutter/material.dart';
import 'package:app/core/constans/app_constants.dart';

/// Clase que contiene los estilos de entrada (InputDecoration) reutilizables de la aplicación
/// Siguiendo el patrón de diseño Singleton para acceder a los estilos de forma estática
class AppStyles {
  // Estilo básico para los bordes de los campos de entrada
  static const inputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: AppConst.primaryLightGreen),
    borderRadius: BorderRadius.all(Radius.circular(10.0)),
  );

  // Estilo para el borde cuando el campo de entrada tiene el foco
  static const focusedInputBorder = OutlineInputBorder(
    borderSide: BorderSide(
      color: AppConst.primaryLightGreen,
      width: 2.0, // Aumenta el ancho para destacar el campo enfocado
    ),
    borderRadius: BorderRadius.all(Radius.circular(10.0)),
  );

  // Estilo para el borde cuando hay un error en la validación del campo
  static const errorInputBorder = OutlineInputBorder(
    borderSide: BorderSide(
      color: AppConst.validationErrorTextColor, // Usa el color de error definido en las constantes
    ),
    borderRadius: BorderRadius.all(Radius.circular(10.0)),
  );

  // Estilo combinado cuando hay error y el campo tiene el foco
  static const focusedErrorInputBorder = OutlineInputBorder(
    borderSide: BorderSide(
      color: AppConst.validationErrorTextColor,
      width: 2.0, // Mantiene consistencia con el estilo focused
    ),
    borderRadius: BorderRadius.all(Radius.circular(10.0)),
  );
}
