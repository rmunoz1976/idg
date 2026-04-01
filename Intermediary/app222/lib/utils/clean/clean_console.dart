import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/material.dart';

/// Limpia la consola de depuración según el entorno de desarrollo.
///
/// Detecta si se está ejecutando en VS Code (usando 'VSCODE_PID') o en otro entorno,
/// y aplica el método adecuado para limpiar la consola.
void clearDebugConsole() {
  // Verifica si el entorno es VS Code
  if (Platform.environment.containsKey('VSCODE_PID')) {
    /// Para VS Code: usa el método de logging con un nombre especial 'CLEAR'
    /// que algunos plugins de VS Code interpretan como señal para limpiar
    developer.log('', name: 'CLEAR');
  } else {
    /// Para otros entornos: usa secuencias ANSI para limpiar la consola
    /// \x1B[2J limpia la pantalla
    /// \x1B[0;0H mueve el cursor a la posición inicial
    debugPrint('\x1B[2J\x1B[0;0H');
  }
}
