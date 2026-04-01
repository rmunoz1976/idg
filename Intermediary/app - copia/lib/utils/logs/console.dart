import 'package:flutter/material.dart';

/// Clase utilitaria para manejar logs en la consola con colores y formato
class Console {
  /// Bandera para habilitar/deshabilitar los logs
  static bool kViewLog = true;

  /// Imprime un mensaje de debug en la consola con colores
  /// Usa verde para el código y amarillo para el mensaje
  static void debug(String code, String message) {
    if (kViewLog) {
      debugPrint('\x1B[92m$code\x1B[0m: \x1B[93m$message\x1B[0m');
    }
  }

  /// Registra un mensaje con información adicional y el método donde ocurrió
  /// Maneja excepciones internamente para evitar fallos en el logging
  static void msg(String? code, Object? extraInfo) {
    if (code == null || extraInfo == null) return;
    try {
      final stackTrace = StackTrace.current;
      var methodName = _getCurrentMethodName(stackTrace);
      methodName = '';

      final message = [
        methodName,
        // Usa rojo para errores/excepciones y blanco para información normal
        ' : ${extraInfo is Exception || extraInfo is Error ? '\x1B[31m$extraInfo\x1B[0m' : '\x1B[37m$extraInfo\x1B[0m'}',
      ].join('');

      /* adicionar salto de linea */
      /*     ].join('\n');      */

      debug(code, message);
    } catch (e) {
      debug(code, '\x1B[31mError generating log: $e\x1B[0m');
    }
  }

  /// Obtiene el nombre del método actual desde el stack trace
  /// Filtra los métodos internos de la clase LogConsole
  static String _getCurrentMethodName(StackTrace stackTrace) {
    try {
      final frames = stackTrace.toString().split('\n');

      for (final frame in frames) {
        if (!frame.contains('LogConsole.msg') &&
            !frame.contains('_getCurrentMethodName')) {
          final match = RegExp(r'#\d+\s+([^\s]+)').firstMatch(frame);
          if (match != null) {
            return match.group(1) ?? 'unknown_method';
          }
        }
      }
      return 'unknown_method';
    } catch (_) {
      return 'error_getting_method_name';
    }
  }
}
