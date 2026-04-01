import 'package:flutter/material.dart';

/// Clase para manejar el registro de errores y mensajes de depuración
/// Utiliza colores ANSI para diferenciar los tipos de mensajes en la consola
class Logger {
  /// Bandera para habilitar/deshabilitar los logs
  static bool kViewLog = true;

  /// Imprime un mensaje de depuración con colores en la consola
  /// El código aparece en verde y el mensaje en amarillo
  static void debug(String code, String message) {
    if (kViewLog) {
      debugPrint('\x1B[92m$code\x1B[0m: \x1B[93m$message\x1B[0m');
    }
  }

  /// Registra un error, incluyendo información adicional y el stack trace
  /// Los errores/excepciones se muestran en rojo, otra información en blanco
  static void err(String code, Object extraInfo) {
    try {
      final stackTrace = StackTrace.current;
      var methodName = _getCurrentMethodName(stackTrace);
      methodName = '';
      final message = [
        methodName,
        ' : ${extraInfo is Exception || extraInfo is Error ? '\x1B[31m$extraInfo\x1B[0m' : '\x1B[37m$extraInfo\x1B[0m'}',
      ].join('');

      /* adicionar salto de linea */
      /*     ].join('\n');      */

      debug(code, message);
    } catch (e) {
      debug(code, '\x1B[31mError generating log: $e\x1B[0m');
    }
  }

  /// Obtiene el nombre del método actual a partir del stack trace
  /// Filtra los métodos internos de la clase para obtener el llamador real
  static String _getCurrentMethodName(StackTrace stackTrace) {
    try {
      final frames = stackTrace.toString().split('\n');
      for (final frame in frames) {
        if (!frame.contains('LogCatch.err') && !frame.contains('_getCurrentMethodName')) {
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
