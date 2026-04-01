import 'dart:convert';
import 'package:flutter/material.dart';

class Result {
  /// Imprime datos JSON en la consola con formato específico
  /// Acorta el campo base64 a los primeros 20 caracteres
  static void jsonData(List<dynamic> data) {
    try {
      // Crear una copia modificada de los datos para imprimir
      final dataForPrint =
          data.map<Map<String, dynamic>>((item) {
            final map = Map<String, dynamic>.from(item);
            if (map['base64'] != null && map['base64'] is String) {
              final base64Str = map['base64'] as String;
              map['base64'] = base64Str.length > 20 ? '${base64Str.substring(0, 20)}...' : base64Str;
            }
            return map;
          }).toList();

      // Formatear el JSON con indentación
      final formattedJson = JsonEncoder.withIndent('  ').convert(dataForPrint);

      // Imprimir con el formato requerido
      debugPrint('KSTEP- 0000:  : jsonData: $formattedJson');
    } catch (e) {
      debugPrint('KSTEP- ERROR: Error al formatear jsonData: $e');
    }
  }
}
